import { Injectable, Logger } from '@nestjs/common';
import {
  generateKeyPairSync,
  createPrivateKey,
  createPublicKey,
  randomBytes,
  type KeyObject,
} from 'node:crypto';
import { readFileSync } from 'node:fs';
import { config } from '../../common/config';

/** Signing key for access tokens and the at-rest key for TOTP secrets. Never logged. */
@Injectable()
export class KeysService {
  private readonly log = new Logger(KeysService.name);
  readonly jwtPrivate: KeyObject;
  readonly jwtPublic: KeyObject;
  readonly mfaKey: Buffer;

  constructor() {
    const c = config();
    if (c.JWT_PRIVATE_KEY_PATH) {
      this.jwtPrivate = createPrivateKey(readFileSync(c.JWT_PRIVATE_KEY_PATH));
    } else {
      if (c.NODE_ENV === 'production')
        throw new Error('JWT_PRIVATE_KEY_PATH is required in production');
      this.log.warn('JWT_PRIVATE_KEY_PATH not set: using an ephemeral Ed25519 key (dev/test only)');
      this.jwtPrivate = generateKeyPairSync('ed25519').privateKey;
    }
    this.jwtPublic = createPublicKey(this.jwtPrivate);

    if (c.MFA_SECRET_KEY) {
      this.mfaKey = Buffer.from(c.MFA_SECRET_KEY, 'base64');
      if (this.mfaKey.length !== 32) throw new Error('MFA_SECRET_KEY must be 32 bytes (base64)');
    } else {
      if (c.NODE_ENV === 'production') throw new Error('MFA_SECRET_KEY is required in production');
      this.log.warn(
        'MFA_SECRET_KEY not set: using an ephemeral key (dev/test only; enrolments will not survive restart)',
      );
      this.mfaKey = randomBytes(32);
    }
  }
}
