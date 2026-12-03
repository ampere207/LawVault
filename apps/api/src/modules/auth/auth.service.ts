import { Injectable } from '@nestjs/common';
import {
  generate as totpGenerate,
  generateSecret,
  generateURI,
  verify as totpVerify,
} from 'otplib';
import { config } from '../../common/config';
import { Problem, problems } from '../../common/problem';
import { PrismaService } from '../../infra/prisma.service';
import { AuditService } from '../audit/audit.service';
import { dummyPasswordCheck, open, seal, verifyPassword } from './crypto';
import { KeysService } from './keys.service';
import { TokensService } from './tokens.service';

const MAX_FAILS = 5;
const ISSUER = 'LawVault';
type Meta = { ip?: string | null; userAgent?: string | null; requestId?: string | null };

/** Lockout grows with repeated failures: 15 min, 30 min, 60 min … capped at 24 h. */
const lockFor = (fails: number) =>
  Math.min(15 * 60_000 * 2 ** Math.max(0, fails - MAX_FAILS), 24 * 3600_000);

@Injectable()
export class AuthService {
  constructor(
    private readonly db: PrismaService,
    private readonly tokens: TokensService,
    private readonly keys: KeysService,
    private readonly audit: AuditService,
  ) {}

  private async failed(userId: string, fails: number, meta: Meta, action: string, reason: string) {
    const lockedUntil = fails >= MAX_FAILS ? new Date(Date.now() + lockFor(fails)) : null;
    await this.db.user.update({
      where: { id: userId },
      data: { failedLogins: fails, lockedUntil },
    });
    await this.audit.record({
      actorUserId: userId,
      action,
      result: 'DENY',
      reason: lockedUntil ? 'LOCKED_OUT' : reason,
      ...meta,
    });
    if (lockedUntil) throw problems.locked(lockedUntil);
  }

  async login(username: string, password: string, meta: Meta) {
    const user = await this.db.user.findUnique({ where: { username: username.toLowerCase() } });
    if (!user) {
      await dummyPasswordCheck(password);
      await this.audit.record({
        action: 'auth.login',
        result: 'DENY',
        reason: 'UNKNOWN_USER',
        ...meta,
      });
      throw problems.unauthenticated('INVALID_CREDENTIALS', 'Username or password is incorrect.');
    }
    if (user.lockedUntil && user.lockedUntil.getTime() > Date.now())
      throw problems.locked(user.lockedUntil);
    if (!(await verifyPassword(user.passwordHash, password))) {
      await this.failed(user.id, user.failedLogins + 1, meta, 'auth.login', 'BAD_PASSWORD');
      throw problems.unauthenticated('INVALID_CREDENTIALS', 'Username or password is incorrect.');
    }
    if (user.status !== 'ACTIVE') {
      await this.audit.record({
        actorUserId: user.id,
        action: 'auth.login',
        result: 'DENY',
        reason: 'ACCOUNT_INACTIVE',
        ...meta,
      });
      throw new Problem(403, 'ACCOUNT_INACTIVE', 'Account is not active');
    }
    await this.audit.record({
      actorUserId: user.id,
      action: 'auth.password',
      result: 'ALLOW',
      ...meta,
    });
    return {
      stage: user.mfaEnrolledAt ? ('MFA_VERIFY' as const) : ('MFA_ENROLL' as const),
      mfaToken: await this.tokens.signMfa(user.id),
    };
  }

  async enrollMfa(mfaToken: string, meta: Meta) {
    const userId = await this.tokens.verifyMfa(mfaToken);
    const user = await this.db.user.findUniqueOrThrow({ where: { id: userId } });
    if (user.mfaEnrolledAt)
      throw problems.conflict('MFA_ALREADY_ENROLLED', 'TOTP is already set up for this account.');
    const secret = generateSecret();
    await this.db.user.update({
      where: { id: userId },
      data: { mfaSecretEnc: seal(this.keys.mfaKey, secret) },
    });
    await this.audit.record({
      actorUserId: userId,
      action: 'auth.mfa.enroll',
      result: 'ALLOW',
      ...meta,
    });
    return {
      otpauthUri: generateURI({ issuer: ISSUER, label: user.username, secret }),
      secret,
      issuer: ISSUER,
      account: user.username,
    };
  }

  async verifyMfa(
    mfaToken: string,
    code: string,
    client: 'web' | 'mobile',
    meta: Meta & { deviceInfo?: string },
  ) {
    const userId = await this.tokens.verifyMfa(mfaToken);
    const user = await this.db.user.findUniqueOrThrow({
      where: { id: userId },
      include: { org: true },
    });
    if (user.lockedUntil && user.lockedUntil.getTime() > Date.now())
      throw problems.locked(user.lockedUntil);
    if (!user.mfaSecretEnc)
      throw problems.conflict('MFA_NOT_ENROLLED', 'Set up your authenticator first.');
    if (user.status !== 'ACTIVE')
      throw new Problem(403, 'ACCOUNT_INACTIVE', 'Account is not active');

    const secret = open(this.keys.mfaKey, user.mfaSecretEnc);
    const result = await totpVerify({
      secret,
      token: code,
      epochTolerance: 30,
      ...(user.mfaLastStep ? { afterTimeStep: user.mfaLastStep } : {}),
    });
    if (!result.valid) {
      await this.failed(user.id, user.failedLogins + 1, meta, 'auth.mfa.verify', 'BAD_TOTP');
      throw problems.unauthenticated(
        'MFA_INVALID',
        'That code is not valid. Codes can only be used once.',
      );
    }
    const step = 'timeStep' in result ? Number(result.timeStep) : null;
    await this.db.user.update({
      where: { id: user.id },
      data: {
        failedLogins: 0,
        lockedUntil: null,
        lastLoginAt: new Date(),
        mfaEnrolledAt: user.mfaEnrolledAt ?? new Date(),
        mfaLastStep: step,
      },
    });
    const { sid, refresh } = await this.tokens.openSession(
      user.id,
      client,
      meta.ip ?? undefined,
      meta.deviceInfo,
    );
    const accessToken = await this.tokens.signAccess({
      sub: user.id,
      org: user.org.code,
      roles: user.roles,
      sid,
      mfa: true,
    });
    await this.audit.record({
      actorUserId: user.id,
      actorOrg: user.org.code,
      actorRoles: user.roles,
      action: 'auth.login',
      result: 'ALLOW',
      resourceType: 'Session',
      resourceId: sid,
      ...meta,
    });
    return {
      accessToken,
      refresh,
      expiresIn: config().ACCESS_TOKEN_TTL_SEC,
      user: {
        id: user.id,
        username: user.username,
        name: user.name,
        org: user.org.code,
        roles: user.roles,
      },
    };
  }

  async refresh(refreshToken: string, meta: Meta) {
    try {
      const r = await this.tokens.rotate(refreshToken);
      const user = await this.db.user.findUniqueOrThrow({
        where: { id: r.userId },
        include: { org: true },
      });
      if (user.status !== 'ACTIVE') {
        await this.tokens.revokeSession(r.sid, 'ACCOUNT_INACTIVE');
        throw problems.unauthenticated('SESSION_REVOKED');
      }
      const accessToken = await this.tokens.signAccess({
        sub: user.id,
        org: user.org.code,
        roles: user.roles,
        sid: r.sid,
        mfa: true,
      });
      return {
        accessToken,
        refresh: r.refresh,
        expiresIn: config().ACCESS_TOKEN_TTL_SEC,
        user: {
          id: user.id,
          username: user.username,
          name: user.name,
          org: user.org.code,
          roles: user.roles,
        },
      };
    } catch (e) {
      if (e instanceof Problem)
        await this.audit.record({
          action: 'auth.refresh',
          result: 'DENY',
          reason: e.code,
          ...meta,
        });
      throw e;
    }
  }

  async logout(sid: string, userId: string, meta: Meta) {
    await this.tokens.revokeSession(sid, 'LOGOUT');
    await this.audit.record({
      actorUserId: userId,
      action: 'auth.logout',
      result: 'ALLOW',
      resourceType: 'Session',
      resourceId: sid,
      ...meta,
    });
  }

  /** Test/dev helper: current TOTP code for a secret (never exposed over HTTP). */
  static currentCode(secret: string) {
    return totpGenerate({ secret });
  }
}
