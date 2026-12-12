import { Injectable } from '@nestjs/common';
import type { z } from 'zod';
import { Problem } from '../../common/problem';
import type { UpdateApprovalPolicyRequest } from '../../contracts';
import type { ApprovalKind, ApprovalPolicy } from '../../generated/prisma/client';
import { PrismaService } from '../../infra/prisma.service';
import type { Actor } from '../../policy/policy';
import { AuditService } from '../audit/audit.service';
import { actorFields, type Meta } from '../cases/case-access.service';
import { personRef } from '../cases/cases.service';

/** The chaincode's own floor (approval.go requiredApprovers) and limits; a policy can only be stricter. */
export const MIN_APPROVERS: Record<ApprovalKind, number> = {
  TRANSFER: 1,
  LEGAL_HOLD_SET: 1,
  LEGAL_HOLD_RELEASE: 1,
  DISPOSITION: 2,
  SEALED_ACCESS: 1,
};
export const MAX_APPROVERS = 5;
export const MAX_TTL_HOURS = 72;

/**
 * approval_policies (spec §11.4). The values are sent with each new approval request; the request on the ledger
 * keeps the values it was created with, so a change never touches open requests.
 */
@Injectable()
export class ApprovalPoliciesService {
  constructor(
    private readonly db: PrismaService,
    private readonly audit: AuditService,
  ) {}

  /** The policy for a new request; the chaincode floor if the row is missing. */
  async forKind(kind: ApprovalKind): Promise<{ required: number; ttlHours: number }> {
    const p = await this.db.approvalPolicy.findUnique({ where: { kind } });
    return {
      required: Math.max(p?.requiredApprovers ?? 0, MIN_APPROVERS[kind]),
      ttlHours: Math.min(p?.ttlHours ?? MAX_TTL_HOURS, MAX_TTL_HOURS),
    };
  }

  private async view(p: ApprovalPolicy) {
    const by = p.updatedById
      ? await this.db.user.findUnique({ where: { id: p.updatedById }, include: { org: true } })
      : null;
    return {
      kind: p.kind,
      requiredApprovers: p.requiredApprovers,
      ttlHours: p.ttlHours,
      minimumApprovers: MIN_APPROVERS[p.kind],
      updatedAt: p.updatedAt.toISOString(),
      updatedBy: by ? personRef(by) : null,
    };
  }

  async list() {
    const rows = await this.db.approvalPolicy.findMany({ orderBy: { kind: 'asc' } });
    return {
      items: await Promise.all(rows.map((p) => this.view(p))),
      maxApprovers: MAX_APPROVERS,
      maxTtlHours: MAX_TTL_HOURS,
    };
  }

  async update(
    actor: Actor,
    kind: ApprovalKind,
    body: z.infer<typeof UpdateApprovalPolicyRequest>,
    meta: Meta,
  ) {
    if (body.requiredApprovers < MIN_APPROVERS[kind])
      throw new Problem(
        422,
        'BELOW_MINIMUM',
        'Below the ledger minimum',
        `${kind} needs at least ${MIN_APPROVERS[kind]} approver(s); the chaincode enforces this.`,
      );
    return this.db.$transaction(async (tx) => {
      const before = await tx.approvalPolicy.findUnique({ where: { kind } });
      const p = await tx.approvalPolicy.upsert({
        where: { kind },
        create: { kind, ...pick(body), updatedById: actor.userId },
        update: { ...pick(body), updatedById: actor.userId },
      });
      await this.audit.record(
        {
          ...actorFields(actor),
          action: 'approvalPolicy.update',
          resourceType: 'ApprovalPolicy',
          resourceId: null,
          result: 'ALLOW',
          reason:
            `${kind}: approvers ${before?.requiredApprovers ?? '-'}→${p.requiredApprovers}, ` +
            `ttl ${before?.ttlHours ?? '-'}h→${p.ttlHours}h · ${body.reason}`.slice(0, 500),
          ...meta,
        },
        tx,
      );
      return this.view(p);
    });
  }
}

const pick = (b: { requiredApprovers: number; ttlHours: number }) => ({
  requiredApprovers: b.requiredApprovers,
  ttlHours: b.ttlHours,
});
