import { Injectable } from '@nestjs/common';
import { Problem, problems } from '../../common/problem';
import type { Role } from '../../generated/prisma/client';
import { PrismaService } from '../../infra/prisma.service';
import { uuidv7 } from '../../infra/ids';
import type { Actor } from '../../policy/policy';
import { AuditService } from '../audit/audit.service';
import { hashPassword } from '../auth/crypto';
import { TokensService } from '../auth/tokens.service';
import { toUserSummary } from './users.mapper';

type Meta = { ip?: string | null; userAgent?: string | null; requestId?: string | null };

@Injectable()
export class UsersService {
  constructor(
    private readonly db: PrismaService,
    private readonly tokens: TokensService,
    private readonly audit: AuditService,
  ) {}

  private actorFields(a: Actor) {
    return { actorUserId: a.userId, actorOrg: a.org, actorRoles: [...a.roles] };
  }

  async list() {
    const users = await this.db.user.findMany({
      include: { org: true },
      orderBy: { username: 'asc' },
    });
    return { items: users.map(toUserSummary) };
  }

  async create(
    actor: Actor,
    input: {
      username: string;
      name: string;
      email: string;
      org: 'POLICE' | 'FSL' | 'COURT';
      roles: Role[];
      password: string;
    },
    meta: Meta,
  ) {
    const org = await this.db.org.findUniqueOrThrow({ where: { code: input.org } });
    const exists = await this.db.user.findFirst({
      where: { OR: [{ username: input.username }, { email: input.email }] },
      select: { id: true },
    });
    if (exists)
      throw problems.conflict(
        'USERNAME_TAKEN',
        'A user with this username or email already exists.',
      );
    const user = await this.db.user.create({
      data: {
        id: uuidv7(),
        orgId: org.id,
        username: input.username,
        name: input.name,
        email: input.email,
        roles: input.roles,
        passwordHash: await hashPassword(input.password),
      },
      include: { org: true },
    });
    await this.audit.record({
      ...this.actorFields(actor),
      action: 'users.create',
      resourceType: 'User',
      resourceId: user.id,
      result: 'ALLOW',
      ...meta,
    });
    return toUserSummary(user);
  }

  async update(
    actor: Actor,
    id: string,
    patch: { roles?: Role[] | undefined; status?: 'ACTIVE' | 'SUSPENDED' | 'REVOKED' | undefined },
    meta: Meta,
  ) {
    const user = await this.db.user.findUnique({ where: { id } });
    if (!user) throw problems.notFound('User');
    if (
      id === actor.userId &&
      ((patch.roles && !patch.roles.includes('SYSTEM_ADMIN')) ||
        (patch.status && patch.status !== 'ACTIVE'))
    )
      throw new Problem(
        409,
        'CANNOT_DEMOTE_SELF',
        'You cannot remove your own admin access or deactivate yourself',
      );
    const updated = await this.db.user.update({
      where: { id },
      data: {
        ...(patch.roles ? { roles: patch.roles } : {}),
        ...(patch.status ? { status: patch.status } : {}),
      },
      include: { org: true },
    });
    if (patch.status && patch.status !== 'ACTIVE')
      await this.tokens.revokeAllForUser(id, `STATUS_${patch.status}`);
    await this.audit.record({
      ...this.actorFields(actor),
      action: 'users.update',
      resourceType: 'User',
      resourceId: id,
      result: 'ALLOW',
      reason: [patch.roles ? 'ROLES' : '', patch.status ? `STATUS_${patch.status}` : '']
        .filter(Boolean)
        .join(','),
      ...meta,
    });
    return toUserSummary(updated);
  }

  async revokeSessions(actor: Actor, id: string, meta: Meta) {
    if (!(await this.db.user.findUnique({ where: { id }, select: { id: true } })))
      throw problems.notFound('User');
    const revoked = await this.tokens.revokeAllForUser(id, 'ADMIN_REVOKE');
    await this.audit.record({
      ...this.actorFields(actor),
      action: 'users.revokeSessions',
      resourceType: 'User',
      resourceId: id,
      result: 'ALLOW',
      reason: `REVOKED_${revoked}`,
      ...meta,
    });
    return { revoked };
  }
}
