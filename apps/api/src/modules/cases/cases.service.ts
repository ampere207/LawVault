import { Injectable } from '@nestjs/common';
import type { z } from 'zod';
import { Problem, problems } from '../../common/problem';
import type { AddCaseMemberRequest, CreateCaseRequest, UpdateCaseRequest } from '../../contracts';
import type { Case, CaseMember, Org, User } from '../../generated/prisma/client';
import { PrismaService } from '../../infra/prisma.service';
import { uuidv7 } from '../../infra/ids';
import { can, type Actor, type ResourceCtx } from '../../policy/policy';
import { AuditService } from '../audit/audit.service';
import { actorFields, CaseAccess, type Meta } from './case-access.service';
import { nextCode } from './codes';

type UserWithOrg = User & { org: Org };
export const personRef = (u: UserWithOrg) => ({
  id: u.id,
  name: u.name,
  username: u.username,
  org: u.org.code,
});

@Injectable()
export class CasesService {
  constructor(
    private readonly db: PrismaService,
    private readonly access: CaseAccess,
    private readonly audit: AuditService,
  ) {}

  private async summaries(actor: Actor, cases: Array<Case & { org: Org }>) {
    if (cases.length === 0) return [];
    const ids = cases.map((c) => c.id);
    const [leads, mine, counts] = await Promise.all([
      this.db.user.findMany({
        where: { id: { in: [...new Set(cases.map((c) => c.leadUserId))] } },
        include: { org: true },
      }),
      this.db.caseMember.findMany({
        where: { caseId: { in: ids }, userId: actor.userId, removedAt: null },
      }),
      this.db.evidence.groupBy({ by: ['caseId'], where: { caseId: { in: ids } }, _count: true }),
    ]);
    const leadById = new Map(leads.map((u) => [u.id, u]));
    const roleByCase = new Map(mine.map((m) => [m.caseId, m.caseRole]));
    const countByCase = new Map(counts.map((c) => [c.caseId, c._count]));
    return cases.map((c) => {
      const lead = leadById.get(c.leadUserId);
      if (!lead) throw new Error(`case ${c.id} has no lead user`);
      return {
        id: c.id,
        code: c.code,
        title: c.title,
        status: c.status,
        sensitivity: c.sensitivity,
        org: c.org.code,
        policeStation: c.policeStation,
        firNumber: c.firNumber,
        offenceSections: c.offenceSections,
        lead: personRef(lead),
        myRole: roleByCase.get(c.id) ?? null,
        evidenceCount: countByCase.get(c.id) ?? 0,
        createdAt: c.createdAt.toISOString(),
        updatedAt: c.updatedAt.toISOString(),
      };
    });
  }

  private async detail(actor: Actor, c: Case & { org: Org }, ctx: ResourceCtx) {
    const [summary] = await this.summaries(actor, [c]);
    if (!summary) throw new Error('unreachable');
    const open = c.status !== 'CLOSED' && c.status !== 'ARCHIVED';
    return {
      ...summary,
      description: c.description,
      can: {
        manageMembers: can(actor, 'caseMembers.manage', ctx).allow,
        edit: can(actor, 'caseMembers.manage', ctx).allow,
        upload: open && can(actor, 'evidence.upload', { ...ctx, originOrg: actor.org }).allow,
        viewCompliance: can(actor, 'dossier.view', ctx).allow,
        generateDossier: can(actor, 'dossier.generate', ctx).allow,
      },
    };
  }

  async list(actor: Actor) {
    const cases = await this.db.case.findMany({
      where: { members: { some: { userId: actor.userId, removedAt: null } } },
      include: { org: true },
      orderBy: { updatedAt: 'desc' },
    });
    return { items: await this.summaries(actor, cases) };
  }

  async create(actor: Actor, input: z.infer<typeof CreateCaseRequest>, meta: Meta) {
    // Role check (case.create) is done and audited by the guard (@Can on the route).
    const org = await this.db.org.findUniqueOrThrow({ where: { code: actor.org } });
    const id = uuidv7();
    const created = await this.db.$transaction(async (tx) => {
      const c = await tx.case.create({
        data: {
          id,
          code: await nextCode(tx, 'CASE'),
          title: input.title,
          description: input.description ?? null,
          firNumber: input.firNumber ?? null,
          policeStation: input.policeStation,
          offenceSections: input.offenceSections ?? [],
          sensitivity: input.sensitivity,
          orgId: org.id,
          leadUserId: actor.userId,
          createdById: actor.userId,
        },
        include: { org: true },
      });
      await tx.caseMember.create({
        data: {
          id: uuidv7(),
          caseId: id,
          userId: actor.userId,
          caseRole: 'LEAD',
          addedById: actor.userId,
        },
      });
      await this.audit.record(
        {
          ...actorFields(actor),
          action: 'case.create',
          resourceType: 'Case',
          resourceId: id,
          caseId: id,
          result: 'ALLOW',
          ...meta,
        },
        tx,
      );
      return c;
    });
    const loaded = await this.access.load(actor, created.id);
    return this.detail(actor, loaded.case, loaded.ctx);
  }

  async get(actor: Actor, id: string, meta: Meta) {
    const { case: c, ctx } = await this.access.authorize(actor, 'case.view', id, meta);
    return this.detail(actor, c, ctx);
  }

  async update(actor: Actor, id: string, patch: z.infer<typeof UpdateCaseRequest>, meta: Meta) {
    // Editing a case is a case-management act: the same rule as managing its members (lead / org supervisor).
    await this.access.authorize(actor, 'caseMembers.manage', id, meta);
    const changed = Object.entries(patch)
      .filter(([, v]) => v !== undefined)
      .map(([k]) => k);
    await this.db.$transaction(async (tx) => {
      await tx.case.update({
        where: { id },
        data: Object.fromEntries(Object.entries(patch).filter(([, v]) => v !== undefined)),
      });
      await this.audit.record(
        {
          ...actorFields(actor),
          action: 'case.update',
          resourceType: 'Case',
          resourceId: id,
          caseId: id,
          result: 'ALLOW',
          reason: changed.join(','),
          ...meta,
        },
        tx,
      );
    });
    const loaded = await this.access.load(actor, id);
    return this.detail(actor, loaded.case, loaded.ctx);
  }

  private memberView(m: CaseMember, u: UserWithOrg) {
    return {
      user: personRef(u),
      roles: u.roles,
      caseRole: m.caseRole,
      addedAt: m.addedAt.toISOString(),
    };
  }

  async members(actor: Actor, id: string, meta: Meta) {
    await this.access.authorize(actor, 'case.view', id, meta);
    const rows = await this.db.caseMember.findMany({
      where: { caseId: id, removedAt: null },
      orderBy: { addedAt: 'asc' },
    });
    const users = await this.db.user.findMany({
      where: { id: { in: rows.map((r) => r.userId) } },
      include: { org: true },
    });
    const byId = new Map(users.map((u) => [u.id, u]));
    return {
      items: rows.flatMap((m) => {
        const u = byId.get(m.userId);
        return u ? [this.memberView(m, u)] : [];
      }),
    };
  }

  async candidates(actor: Actor, id: string, meta: Meta) {
    await this.access.authorize(actor, 'caseMembers.manage', id, meta);
    const current = await this.db.caseMember.findMany({
      where: { caseId: id, removedAt: null },
      select: { userId: true },
    });
    const users = await this.db.user.findMany({
      where: {
        status: 'ACTIVE',
        id: { notIn: current.map((c) => c.userId) },
        NOT: { roles: { has: 'SYSTEM_ADMIN' } },
      },
      include: { org: true },
      orderBy: { name: 'asc' },
    });
    return { items: users.map((u) => ({ ...personRef(u), roles: u.roles })) };
  }

  async addMember(
    actor: Actor,
    id: string,
    input: z.infer<typeof AddCaseMemberRequest>,
    meta: Meta,
  ) {
    await this.access.authorize(actor, 'caseMembers.manage', id, meta);
    const user = await this.db.user.findUnique({
      where: { id: input.userId },
      include: { org: true },
    });
    if (!user) throw problems.notFound('User');
    // Separation of duties: system administrators never join cases (spec §3.2).
    if (user.status !== 'ACTIVE' || user.roles.includes('SYSTEM_ADMIN'))
      throw new Problem(409, 'USER_NOT_ELIGIBLE', 'This user cannot be added to a case');
    const existing = await this.db.caseMember.findFirst({
      where: { caseId: id, userId: user.id, removedAt: null },
    });
    if (existing)
      throw problems.conflict('ALREADY_MEMBER', 'This user is already a member of the case.');
    const m = await this.db.$transaction(async (tx) => {
      const row = await tx.caseMember.create({
        data: {
          id: uuidv7(),
          caseId: id,
          userId: user.id,
          caseRole: input.caseRole,
          addedById: actor.userId,
        },
      });
      await this.audit.record(
        {
          ...actorFields(actor),
          action: 'caseMembers.add',
          resourceType: 'User',
          resourceId: user.id,
          caseId: id,
          result: 'ALLOW',
          reason: input.caseRole,
          ...meta,
        },
        tx,
      );
      return row;
    });
    return this.memberView(m, user);
  }

  async removeMember(actor: Actor, id: string, userId: string, meta: Meta) {
    const { case: c } = await this.access.authorize(actor, 'caseMembers.manage', id, meta);
    const m = await this.db.caseMember.findFirst({
      where: { caseId: id, userId, removedAt: null },
    });
    if (!m) throw problems.notFound('Case member');
    if (m.caseRole === 'LEAD' || c.leadUserId === userId)
      throw new Problem(409, 'CANNOT_REMOVE_LEAD', 'The case lead cannot be removed');
    await this.db.$transaction(async (tx) => {
      await tx.caseMember.update({
        where: { id: m.id },
        data: { removedAt: new Date(), removedById: actor.userId },
      });
      await this.audit.record(
        {
          ...actorFields(actor),
          action: 'caseMembers.remove',
          resourceType: 'User',
          resourceId: userId,
          caseId: id,
          result: 'ALLOW',
          ...meta,
        },
        tx,
      );
    });
  }
}
