import {
  generateKeyPairSync,
  createPrivateKey,
  createPublicKey,
  type KeyObject,
} from 'node:crypto';
import { readFileSync } from 'node:fs';
import { Injectable, Logger } from '@nestjs/common';
import { SignJWT, jwtVerify, errors as joseErrors } from 'jose';
import { config } from '../../common/config';
import { Problem } from '../../common/problem';
import { uuidv7 } from '../../infra/ids';

const ISSUER = 'lawvault-api';
const AUDIENCE = 'ai-service';
const TYP = 'lv-scope+jwt';

/** What the AI service may read on behalf of one user, for a few minutes (spec §6.2). */
export interface ScopeClaims {
  sub: string;
  cases: string[];
  sid: string;
  mfa: boolean;
  jti: string;
}

/**
 * Copilot scope tokens: Ed25519 JWTs (`aud=ai-service`, `sub`, `cases`, `exp ≤ 5 min`) signed with their own key.
 * The AI service checks them on entry; every tool call back to the API is checked again here, and the API also
 * re-runs the policy for the user, so a token never outlives a revoked membership.
 */
@Injectable()
export class ScopeTokens {
  private readonly log = new Logger(ScopeTokens.name);
  private readonly privateKey: KeyObject;
  readonly publicKey: KeyObject;

  constructor() {
    const c = config();
    if (c.SCOPE_TOKEN_KEY_PATH) {
      this.privateKey = createPrivateKey(readFileSync(c.SCOPE_TOKEN_KEY_PATH));
    } else {
      if (c.NODE_ENV === 'production')
        throw new Error('SCOPE_TOKEN_KEY_PATH is required in production');
      this.log.warn('SCOPE_TOKEN_KEY_PATH not set: using an ephemeral Ed25519 key (dev/test only)');
      this.privateKey = generateKeyPairSync('ed25519').privateKey;
    }
    this.publicKey = createPublicKey(this.privateKey);
    if (this.publicKey.asymmetricKeyType !== 'ed25519')
      throw new Error('SCOPE_TOKEN_KEY_PATH must hold an Ed25519 key');
  }

  publicPem(): string {
    return this.publicKey.export({ type: 'spki', format: 'pem' }).toString();
  }

  mint(claims: Omit<ScopeClaims, 'jti'>): Promise<string> {
    return new SignJWT({ cases: claims.cases, sid: claims.sid, mfa: claims.mfa })
      .setProtectedHeader({ alg: 'EdDSA', typ: TYP })
      .setSubject(claims.sub)
      .setIssuer(ISSUER)
      .setAudience(AUDIENCE)
      .setJti(uuidv7())
      .setIssuedAt()
      .setExpirationTime(`${config().SCOPE_TOKEN_TTL_SEC}s`)
      .sign(this.privateKey);
  }

  async verify(token: string): Promise<ScopeClaims> {
    try {
      const { payload } = await jwtVerify(token, this.publicKey, {
        issuer: ISSUER,
        audience: AUDIENCE,
        algorithms: ['EdDSA'],
        typ: TYP,
        maxTokenAge: `${config().SCOPE_TOKEN_TTL_SEC + 5}s`,
      });
      const cases = payload['cases'];
      if (!Array.isArray(cases) || !cases.every((x) => typeof x === 'string'))
        throw new Error('cases');
      return {
        sub: String(payload.sub),
        cases,
        sid: String(payload['sid']),
        mfa: payload['mfa'] === true,
        jti: String(payload.jti),
      };
    } catch (e) {
      throw new Problem(
        401,
        'SCOPE_TOKEN_INVALID',
        e instanceof joseErrors.JWTExpired ? 'Scope token expired' : 'Scope token invalid',
      );
    }
  }
}
