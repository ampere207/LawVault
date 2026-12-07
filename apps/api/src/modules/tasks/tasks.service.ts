import { Injectable } from '@nestjs/common';
import type { z } from 'zod';
import { problems } from '../../common/problem';
import type {
  CompleteTaskRequest,
  CreateTaskRequest,
  UpdateTaskRequest,
} from '../../contracts/tasks';
import type { Prisma, Task } from '../../generated/prisma/client';
import { uuidv7 } from '../../infra/ids';
import { PrismaService } from '../../infra/prisma.service';
import { can, type Actor, type ResourceCtx } from '../../policy/policy';
import { AuditService } from '../audit/audit.service';
import { actorFields, CaseAccess, type Meta } from '../cases/case-access.service';
import { personRef } from '../cases/cases.service';
import { travelConflicts, type TimedPoint } from './conflicts';

type Ref = ReturnType<typeof personRef>;

/**
 * Field tasking and the case map (spec §18). Tasks are plain case data (not ledger records); every change is
 * audited. The map shows each location claim with its source and accuracy; items without one are listed apart,
 * and implausible travel is flagged for review, never corrected.
 */
@Injectable()
export class TasksService {
  constructor(
    private readonly db: PrismaService,
    private readonly audit: AuditService,
    private readonly access: CaseAccess,
  ) {}

  // ---- map ------------------------------------------------------------------------------------------------------

  async map(actor: Actor, caseId: string, meta: Meta) {
    const { ctx } = await this.access.authorize(actor, 'case.view', caseId, meta);
    const evs = await this.db.evidence.findMany({
      where: { caseId, kind: 'ORIGINAL' },
      include: { metadata: true },
      orderBy: { createdAt: 'asc' },
    });
    const ids = evs.map((e) => e.id);
    const [captures, flags, tasks] = await Promise.all([
      this.db.captureRecord.findMany({
        where: { evidenceId: { in: ids }, taskId: { not: null } },
        select: { evidenceId: true, taskId: true },
      }),
      this.db.anomaly.findMany({
        where: {
          caseId,
          kind: 'LOCATION_TIME_CONFLICT',
          status: { in: ['OPEN', 'ESCALATED'] },
        },
      }),
      this.db.task.findMany({ where: { caseId }, orderBy: { createdAt: 'asc' } }),
    ]);
    const people = await this.people(evs.map((e) => e.uploadedById));
    const taskOf = new Map<string, string>();
    for (const t of tasks) for (const e of t.evidenceIds) taskOf.set(e, t.id);
    for (const c of captures) if (c.evidenceId && c.taskId) taskOf.set(c.evidenceId, c.taskId);

    const points = [];
    const noLocation = [];
    const timed: TimedPoint[] = [];
    for (const e of evs) {
      const m = e.metadata;
      if (!m || m.lat === null || m.lon === null || m.locationSource === 'NONE') {
        noLocation.push({
          evidenceId: e.id,
          code: e.code,
          title: e.title,
          mediaType: e.mediaType,
          receivedAt: (m?.receivedAt ?? e.createdAt).toISOString(),
        });
        continue;
      }
      points.push({
        evidenceId: e.id,
        code: e.code,
        title: e.title,
        mediaType: e.mediaType,
        integrity: e.integrity,
        lat: m.lat,
        lon: m.lon,
        accuracyM: m.accuracyM,
        locationSource: m.locationSource,
        capturedAt: m.capturedAt?.toISOString() ?? null,
        capturedAtSource: m.capturedAtSource,
        receivedAt: m.receivedAt.toISOString(),
        collector: people.get(e.uploadedById) ?? null,
        deviceId: e.deviceId,
        taskId: taskOf.get(e.id) ?? null,
      });
      if (m.capturedAt)
        timed.push({
          evidenceId: e.id,
          source: e.deviceId ?? e.uploadedById,
          lat: m.lat,
          lon: m.lon,
          accuracyM: m.accuracyM,
          at: m.capturedAt,
          uncertaintySec: m.capturedAtUncertaintySec,
        });
    }
    const conflicts = [
      ...travelConflicts(timed).map((c) => ({
        kind: 'TRAVEL_SPEED' as const,
        evidenceIds: c.evidenceIds,
        summary: `Same source ${(c.distanceM / 1000).toFixed(1)} km apart within ${Math.max(1, Math.round(c.seconds / 60))} min (≈${c.speedKmh} km/h) — flagged for review`,
        distanceM: c.distanceM,
        seconds: c.seconds,
        anomalyId: null,
      })),
      ...flags.flatMap((f) =>
        f.evidenceId
          ? [
              {
                kind: 'SCREENING_FLAG' as const,
                evidenceIds: [f.evidenceId],
                summary: f.summary,
                distanceM: null,
                seconds: null,
                anomalyId: f.id,
              },
            ]
          : [],
      ),
    ];
    await this.record(actor, 'map.view', 'Case', caseId, caseId, meta);
    return { points, noLocation, tasks: await this.views(actor, tasks, ctx), conflicts };
  }

  // ---- tasks ----------------------------------------------------------------------------------------------------

  async list(actor: Actor, caseId: string, meta: Meta) {
    const { ctx } = await this.access.authorize(actor, 'case.view', caseId, meta);
    const rows = await this.db.task.findMany({
      where: { caseId },
      orderBy: [{ status: 'asc' }, { dueAt: 'asc' }, { createdAt: 'desc' }],
    });
    return {
      items: await this.views(actor, rows, ctx),
      canManage: can(actor, 'task.manage', ctx).allow,
    };
  }

  async mine(actor: Actor) {
    const weekAgo = new Date(Date.now() - 7 * 86_400_000);
    const rows = await this.db.task.findMany({
      where: {
        assigneeId: actor.userId,
        OR: [{ status: 'OPEN' }, { updatedAt: { gte: weekAgo } }],
      },
      orderBy: [{ status: 'asc' }, { dueAt: 'asc' }, { createdAt: 'desc' }],
      take: 200,
    });
    return { items: await this.views(actor, rows), canManage: false };
  }

  async create(actor: Actor, caseId: string, b: z.infer<typeof CreateTaskRequest>, meta: Meta) {
    const { ctx } = await this.access.authorize(actor, 'task.manage', caseId, meta);
    if (b.assigneeId) await this.assertMember(caseId, b.assigneeId);
    const t = await this.db.task.create({
      data: {
        id: uuidv7(),
        caseId,
        title: b.title,
        kind: b.kind,
        instructions: b.instructions ?? null,
        lat: b.lat,
        lon: b.lon,
        radiusM: b.radiusM,
        assigneeId: b.assigneeId ?? null,
        dueAt: b.dueAt ? new Date(b.dueAt) : null,
        createdById: actor.userId,
      },
    });
    await this.record(actor, 'task.create', 'Task', t.id, caseId, meta, assignNote(t));
    const [v] = await this.views(actor, [t], ctx);
    return v;
  }

  async update(actor: Actor, id: string, b: z.infer<typeof UpdateTaskRequest>, meta: Meta) {
    const t = await this.load(id);
    const { ctx } = await this.access.authorize(actor, 'task.manage', t.caseId, meta);
    if (t.status === 'DONE')
      throw problems.conflict('TASK_DONE', 'A completed task cannot be changed.');
    if (b.assigneeId) await this.assertMember(t.caseId, b.assigneeId);
    const data: Prisma.TaskUpdateInput = {
      ...(b.title !== undefined ? { title: b.title } : {}),
      ...(b.kind !== undefined ? { kind: b.kind } : {}),
      ...(b.instructions !== undefined ? { instructions: b.instructions } : {}),
      ...(b.lat !== undefined ? { lat: b.lat } : {}),
      ...(b.lon !== undefined ? { lon: b.lon } : {}),
      ...(b.radiusM !== undefined ? { radiusM: b.radiusM } : {}),
      ...(b.assigneeId !== undefined ? { assigneeId: b.assigneeId } : {}),
      ...(b.dueAt !== undefined ? { dueAt: b.dueAt ? new Date(b.dueAt) : null } : {}),
      ...(b.status !== undefined ? { status: b.status } : {}),
    };
    const u = await this.db.task.update({ where: { id }, data });
    await this.record(
      actor,
      b.status === 'CANCELLED' ? 'task.cancel' : 'task.update',
      'Task',
      id,
      t.caseId,
      meta,
      `${Object.keys(data).join(',')}${b.assigneeId !== undefined ? ` ${assignNote(u)}` : ''}`,
    );
    const [v] = await this.views(actor, [u], ctx);
    return v;
  }

  async complete(actor: Actor, id: string, b: z.infer<typeof CompleteTaskRequest>, meta: Meta) {
    const t = await this.load(id);
    const { ctx } = await this.access.load(actor, t.caseId);
    const own = { ...ctx, isTaskAssignee: t.assigneeId === actor.userId };
    // The assignee completes; a planner (investigator/supervisor) may close it for them.
    if (!can(actor, 'task.complete', own).allow)
      await this.access.enforce(
        actor,
        'task.manage',
        ctx,
        { resourceType: 'Task', resourceId: id, caseId: t.caseId },
        meta,
      );
    if (t.status === 'CANCELLED')
      throw problems.conflict('TASK_CANCELLED', 'This task was cancelled.');
    if (t.status === 'DONE') {
      // An offline retry of the same completion is answered with the current state.
      const [v] = await this.views(actor, [t], ctx);
      return v;
    }
    const asked = b.evidenceIds ?? [];
    const linked = asked.length
      ? await this.db.evidence.findMany({
          where: { id: { in: asked }, caseId: t.caseId },
          select: { id: true },
        })
      : [];
    if (linked.length !== new Set(asked).size)
      throw problems.conflict('EVIDENCE_NOT_IN_CASE', 'Linked evidence must belong to this case.');
    const captured = await this.db.captureRecord.findMany({
      where: { taskId: id, caseId: t.caseId, evidenceId: { not: null } },
      select: { evidenceId: true },
    });
    const evidenceIds = [
      ...new Set([...asked, ...captured.flatMap((c) => (c.evidenceId ? [c.evidenceId] : []))]),
    ];
    const u = await this.db.task.update({
      where: { id },
      data: {
        status: 'DONE',
        evidenceIds,
        completionNote: b.note ?? null,
        completedAt: new Date(),
        completedById: actor.userId,
      },
    });
    await this.record(
      actor,
      'task.complete',
      'Task',
      id,
      t.caseId,
      meta,
      `${evidenceIds.length} evidence linked`,
    );
    const [v] = await this.views(actor, [u], ctx);
    return v;
  }

  // ---- helpers --------------------------------------------------------------------------------------------------

  private async load(id: string) {
    const t = await this.db.task.findUnique({ where: { id } });
    if (!t) throw problems.notFound('Task');
    return t;
  }

  private async assertMember(caseId: string, userId: string) {
    const m = await this.db.caseMember.findFirst({ where: { caseId, userId, removedAt: null } });
    if (!m)
      throw problems.conflict(
        'ASSIGNEE_NOT_MEMBER',
        'Add the officer to the case before assigning them a task.',
      );
  }

  private async people(ids: Array<string | null>) {
    const want = [...new Set(ids.filter((x): x is string => !!x))];
    const users = want.length
      ? await this.db.user.findMany({ where: { id: { in: want } }, include: { org: true } })
      : [];
    return new Map<string, Ref>(users.map((u) => [u.id, personRef(u)]));
  }

  /** `caseCtx` is the caller's context for these tasks' case; omitted for the cross-case "mine" list. */
  private async views(actor: Actor, rows: Task[], caseCtx?: ResourceCtx) {
    const people = await this.people(
      rows.flatMap((r) => [r.assigneeId, r.createdById, r.completedById]),
    );
    const evIds = [...new Set(rows.flatMap((r) => r.evidenceIds))];
    const caseIds = [...new Set(rows.map((r) => r.caseId))];
    const [evs, cases] = await Promise.all([
      evIds.length
        ? this.db.evidence.findMany({
            where: { id: { in: evIds } },
            select: { id: true, code: true, title: true },
          })
        : [],
      this.db.case.findMany({ where: { id: { in: caseIds } }, select: { id: true, code: true } }),
    ]);
    const evById = new Map(evs.map((e) => [e.id, e]));
    const codes = new Map(cases.map((c) => [c.id, c.code]));
    const now = Date.now();
    return rows.map((r) => {
      const open = r.status === 'OPEN';
      const own = { ...(caseCtx ?? {}), isTaskAssignee: r.assigneeId === actor.userId };
      return {
        id: r.id,
        caseId: r.caseId,
        caseCode: codes.get(r.caseId) ?? '',
        title: r.title,
        kind: r.kind,
        instructions: r.instructions,
        lat: r.lat,
        lon: r.lon,
        radiusM: r.radiusM,
        assignee: r.assigneeId ? (people.get(r.assigneeId) ?? null) : null,
        dueAt: r.dueAt?.toISOString() ?? null,
        overdue: open && !!r.dueAt && r.dueAt.getTime() < now,
        status: r.status,
        evidence: r.evidenceIds.flatMap((id) => {
          const e = evById.get(id);
          return e ? [e] : [];
        }),
        completionNote: r.completionNote,
        completedAt: r.completedAt?.toISOString() ?? null,
        completedBy: r.completedById ? (people.get(r.completedById) ?? null) : null,
        createdBy: people.get(r.createdById) ?? null,
        createdAt: r.createdAt.toISOString(),
        updatedAt: r.updatedAt.toISOString(),
        can: {
          manage: r.status !== 'DONE' && !!caseCtx && can(actor, 'task.manage', caseCtx).allow,
          complete: open && can(actor, 'task.complete', own).allow,
        },
      };
    });
  }

  private async record(
    actor: Actor,
    action: string,
    resourceType: string,
    resourceId: string,
    caseId: string,
    meta: Meta,
    reason?: string,
  ) {
    await this.audit.record({
      ...actorFields(actor),
      action,
      resourceType,
      resourceId,
      caseId,
      result: 'ALLOW',
      ...(reason ? { reason } : {}),
      ...meta,
    });
  }
}

const assignNote = (t: Task) => (t.assigneeId ? `assignee=${t.assigneeId}` : 'unassigned');
