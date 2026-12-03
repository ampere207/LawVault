import { Injectable } from '@nestjs/common';
import { SignJWT, jwtVerify, errors as joseErrors } from 'jose';
import { config } from '../../common/config';
import { problems } from '../../common/problem';
import { PrismaService } from '../../infra/prisma.service';
import { RedisService } from '../../infra/redis.service';
import { uuidv7 } from '../../infra/ids';
import type { OrgCode, Role } from '../../policy/policy';
import { randomToken, sha256Hex } from './crypto';
import { KeysService } from './keys.service';

export interface AccessClaims {
  sub: string;
  org: OrgCode;
  roles: Role[];
  sid: string;
  mfa: boolean;
}

const ISSUER = 'lawvault-api';
const SESSION_KEY = (sid: string) => `lv:sess:${sid}`;

@Injectable()
export class TokensService {
  constructor(
    private readonly keys: KeysService,
    private readonly db: PrismaService,
    private readonly redis: RedisService,
  ) {}

  async signAccess(claims: AccessClaims): Promise<string> {
    return new SignJWT({ org: claims.org, roles: claims.roles, sid: claims.sid, mfa: claims.mfa })
      .setProtectedHeader({ alg: 'EdDSA', typ: 'at+jwt' })
      .setSubject(claims.sub)
      .setIssuer(ISSUER)
      .setAudience('lawvault')
      .setIssuedAt()
      .setExpirationTime(`${config().ACCESS_TOKEN_TTL_SEC}s`)
      .sign(this.keys.jwtPrivate);
  }

  async verifyAccess(token: string): Promise<AccessClaims> {
    try {
      const { payload } = await jwtVerify(token, this.keys.jwtPublic, {
        issuer: ISSUER,
        audience: 'lawvault',
        algorithms: ['EdDSA'],
        typ: 'at+jwt',
      });
      return {
        sub: String(payload.sub),
        org: payload['org'] as OrgCode,
        roles: payload['roles'] as Role[],
        sid: String(payload['sid']),
        mfa: payload['mfa'] === true,
      };
    } catch (e) {
      throw problems.unauthenticated(
        e instanceof joseErrors.JWTExpired ? 'TOKEN_EXPIRED' : 'TOKEN_INVALID',
      );
    }
  }

  /** Short-lived token that only proves the password step (5 min, audience "mfa"). */
  async signMfa(userId: string): Promise<string> {
    return new SignJWT({ stage: 'mfa' })
      .setProtectedHeader({ alg: 'EdDSA', typ: 'mfa+jwt' })
      .setSubject(userId)
      .setIssuer(ISSUER)
      .setAudience('lawvault-mfa')
      .setIssuedAt()
      .setExpirationTime('5m')
      .sign(this.keys.jwtPrivate);
  }

  async verifyMfa(token: string): Promise<string> {
    try {
      const { payload } = await jwtVerify(token, this.keys.jwtPublic, {
        issuer: ISSUER,
        audience: 'lawvault-mfa',
        algorithms: ['EdDSA'],
        typ: 'mfa+jwt',
      });
      return String(payload.sub);
    } catch {
      throw problems.unauthenticated('MFA_TOKEN_INVALID', 'Sign in again with your password.');
    }
  }

  /** New session + first refresh token. */
  async openSession(
    userId: string,
    clientType: 'web' | 'mobile',
    ip?: string,
    deviceInfo?: string,
  ) {
    const sid = uuidv7();
    const refresh = randomToken();
    const expiresAt = new Date(Date.now() + config().REFRESH_TOKEN_TTL_SEC * 1000);
    await this.db.session.create({
      data: {
        id: sid,
        userId,
        clientType,
        ip: ip ?? null,
        deviceInfo: deviceInfo?.slice(0, 200) ?? null,
        expiresAt,
        tokens: { create: { id: uuidv7(), tokenHash: sha256Hex(refresh) } },
      },
    });
    await this.redis.set(SESSION_KEY(sid), 'active', 'EX', 60);
    return { sid, refresh, expiresAt };
  }

  /**
   * Rotate a refresh token. A token that was already used means it was copied: the whole session (token family)
   * is revoked (spec §11.2 reuse detection).
   */
  async rotate(refresh: string) {
    const row = await this.db.refreshToken.findUnique({
      where: { tokenHash: sha256Hex(refresh) },
      include: { session: true },
    });
    if (!row) throw problems.unauthenticated('REFRESH_INVALID');
    const s = row.session;
    if (s.revokedAt) throw problems.unauthenticated('SESSION_REVOKED');
    if (s.expiresAt.getTime() < Date.now())
      throw problems.unauthenticated('REFRESH_INVALID', 'Session expired.');
    if (row.usedAt) {
      await this.revokeSession(s.id, 'REFRESH_REUSE_DETECTED');
      throw problems.unauthenticated(
        'REFRESH_REUSED',
        'This sign-in was revoked for your safety. Sign in again.',
      );
    }
    const next = randomToken();
    // Mark-used and insert in one transaction; the conditional update guards against concurrent reuse.
    const used = await this.db.$transaction(async (tx) => {
      const u = await tx.refreshToken.updateMany({
        where: { id: row.id, usedAt: null },
        data: { usedAt: new Date() },
      });
      if (u.count !== 1) return false;
      await tx.refreshToken.create({
        data: { id: uuidv7(), sessionId: s.id, tokenHash: sha256Hex(next) },
      });
      return true;
    });
    if (!used) {
      await this.revokeSession(s.id, 'REFRESH_REUSE_DETECTED');
      throw problems.unauthenticated('REFRESH_REUSED');
    }
    return { sid: s.id, userId: s.userId, refresh: next, expiresAt: s.expiresAt };
  }

  async revokeSession(sid: string, reason: string): Promise<void> {
    await this.db.session.updateMany({
      where: { id: sid, revokedAt: null },
      data: { revokedAt: new Date(), revokeReason: reason },
    });
    await this.redis.set(SESSION_KEY(sid), 'revoked', 'EX', config().REFRESH_TOKEN_TTL_SEC);
  }

  async revokeAllForUser(userId: string, reason: string): Promise<number> {
    const live = await this.db.session.findMany({
      where: { userId, revokedAt: null },
      select: { id: true },
    });
    for (const s of live) await this.revokeSession(s.id, reason);
    return live.length;
  }

  /** Called on every authenticated request: revocation takes effect immediately (spec §11.2). */
  async assertSessionActive(sid: string): Promise<void> {
    const cached = await this.redis.get(SESSION_KEY(sid));
    if (cached === 'active') return;
    if (cached === 'revoked') throw problems.unauthenticated('SESSION_REVOKED');
    const s = await this.db.session.findUnique({
      where: { id: sid },
      select: { revokedAt: true, expiresAt: true },
    });
    if (!s || s.revokedAt || s.expiresAt.getTime() < Date.now()) {
      await this.redis.set(SESSION_KEY(sid), 'revoked', 'EX', 300);
      throw problems.unauthenticated('SESSION_REVOKED');
    }
    await this.redis.set(SESSION_KEY(sid), 'active', 'EX', 60);
  }
}
