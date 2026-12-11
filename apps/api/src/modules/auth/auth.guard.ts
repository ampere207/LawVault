import { Injectable, Logger, type CanActivate, type ExecutionContext } from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import { Problem, problems } from '../../common/problem';
import { PrismaService } from '../../infra/prisma.service';
import { can } from '../../policy/policy';
import { AuditService } from '../audit/audit.service';
import { CAN, IS_PUBLIC, type AuthedRequest, type CanMeta } from './decorators';
import { reqMeta } from './request-meta';
import { TokensService } from './tokens.service';

/**
 * Global guard: every route requires a valid access token from an active session, unless marked @Public().
 * Routes marked @Can() also get a coarse policy check here (denials are audited). Fine-grained, resource-aware
 * checks are done inside services (spec §11.3).
 */
/** Rejected requests audited per client address and minute; the rest are only logged, so anonymous traffic
 * cannot flood the hash-chained audit table (every audit write is serialised). */
export const UNAUTH_AUDIT_PER_MINUTE = 20;

@Injectable()
export class AuthGuard implements CanActivate {
  private readonly log = new Logger(AuthGuard.name);
  private readonly unauthSeen = new Map<string, { minute: number; count: number }>();

  constructor(
    private readonly reflector: Reflector,
    private readonly tokens: TokensService,
    private readonly db: PrismaService,
    private readonly audit: AuditService,
  ) {}

  async canActivate(ctx: ExecutionContext): Promise<boolean> {
    const targets = [ctx.getHandler(), ctx.getClass()];
    if (this.reflector.getAllAndOverride<boolean>(IS_PUBLIC, targets)) return true;

    const req = ctx.switchToHttp().getRequest<AuthedRequest>();
    let subject: string | null = null;
    let user;
    let claims;
    try {
      const header = req.headers.authorization;
      if (!header?.startsWith('Bearer ')) throw problems.unauthenticated();
      claims = await this.tokens.verifyAccess(header.slice(7));
      subject = claims.sub; // the signature is genuine from here on
      await this.tokens.assertSessionActive(claims.sid);
      // Status and roles are read fresh so suspensions and role changes apply on the next request.
      user = await this.db.user.findUnique({ where: { id: claims.sub }, include: { org: true } });
      if (!user) throw problems.unauthenticated('SESSION_REVOKED');
    } catch (e) {
      if (e instanceof Problem && e.getStatus() === 401)
        await this.auditRejected(req, e.code, subject);
      throw e;
    }
    req.actor = {
      userId: user.id,
      org: user.org.code,
      roles: user.roles,
      status: user.status,
      mfa: claims.mfa,
    };
    (req as AuthedRequest & { sid?: string }).sid = claims.sid;

    const meta = this.reflector.getAllAndOverride<CanMeta | undefined>(CAN, targets);
    const decision = meta
      ? can(req.actor, meta.action)
      : can(req.actor, 'audit.view', { auditScope: 'own' });
    // Without @Can, still reject inactive accounts / missing MFA (the policy's global rules).
    if (!meta && (decision.reason === 'ACCOUNT_INACTIVE' || decision.requires === 'MFA_STEP_UP')) {
      throw decision.reason === 'ACCOUNT_INACTIVE'
        ? problems.unauthenticated('ACCOUNT_INACTIVE')
        : problems.forbidden(decision.reason, decision.requires);
    }
    if (meta && !decision.allow) {
      await this.audit.record({
        actorUserId: user.id,
        actorOrg: user.org.code,
        actorRoles: user.roles,
        action: meta.action,
        resourceType: meta.resourceType ?? null,
        result: 'DENY',
        reason: decision.reason,
        ...reqMeta(req),
      });
      throw problems.forbidden(decision.reason, decision.requires);
    }
    return true;
  }

  /** Spec §11.6: a request for a protected resource is audited even when its token is missing or refused. */
  private async auditRejected(req: AuthedRequest, code: string, subject: string | null) {
    const meta = reqMeta(req);
    const key = meta.ip ?? 'unknown';
    const minute = Math.floor(Date.now() / 60_000);
    const seen = this.unauthSeen.get(key);
    const count = seen && seen.minute === minute ? seen.count + 1 : 1;
    this.unauthSeen.set(key, { minute, count });
    if (this.unauthSeen.size > 10_000) this.unauthSeen.clear();
    if (count > UNAUTH_AUDIT_PER_MINUTE) {
      if (count === UNAUTH_AUDIT_PER_MINUTE + 1)
        this.log.warn(
          `more than ${UNAUTH_AUDIT_PER_MINUTE} rejected requests in a minute from one address`,
        );
      return;
    }
    await this.audit.record({
      actorUserId: subject,
      action: 'auth.reject',
      resourceType: 'route',
      resourceId: `${req.method} ${(req as { routeOptions?: { url?: string } }).routeOptions?.url ?? '?'}`,
      result: 'DENY',
      reason: code,
      ...meta,
    });
  }
}
