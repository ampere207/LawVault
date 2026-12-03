import { Injectable } from '@nestjs/common';
import { createCipheriv, randomBytes } from 'node:crypto';
import { createReadStream } from 'node:fs';
import { mkdir, open, rm } from 'node:fs/promises';
import { join } from 'node:path';
import { config } from '../../common/config';
import { RedisService } from '../../infra/redis.service';

/**
 * Upload quarantine (spec §10): bytes of an in-progress upload are written to local disk already encrypted, with
 * AES-256-CTR under a random per-upload key that lives only in Redis (with the upload's TTL). CTR lets a resumed
 * upload continue at any byte offset. Nothing here is evidence yet: finalize re-hashes the plaintext, seals it as
 * LVENC1 under a Vault-wrapped DEK, and deletes the quarantine file. If Redis loses the key, the bytes are
 * unreadable and the upload must restart — a deliberate trade-off for never writing plaintext to disk.
 */
@Injectable()
export class Quarantine {
  constructor(private readonly redis: RedisService) {}

  private dir() {
    return join(config().UPLOAD_DIR, 'quarantine');
  }
  path(uploadId: string) {
    return join(this.dir(), `${uploadId}.bin`);
  }
  stagingPath(uploadId: string) {
    return join(config().UPLOAD_DIR, 'staging', `${uploadId}.lvenc`);
  }
  private keyName(uploadId: string) {
    return `lv:upload:qkey:${uploadId}`;
  }

  async create(uploadId: string, ttlSec: number) {
    await mkdir(this.dir(), { recursive: true, mode: 0o700 });
    await mkdir(join(config().UPLOAD_DIR, 'staging'), { recursive: true, mode: 0o700 });
    const material = randomBytes(48); // key(32) ‖ iv(16)
    await this.redis.set(this.keyName(uploadId), material.toString('base64'), 'EX', ttlSec);
    const fh = await open(this.path(uploadId), 'wx', 0o600);
    await fh.close();
  }

  private async material(uploadId: string) {
    const b64 = await this.redis.get(this.keyName(uploadId));
    if (!b64) return null;
    const raw = Buffer.from(b64, 'base64');
    return { key: raw.subarray(0, 32), iv: raw.subarray(32, 48) };
  }

  /** CTR cipher positioned at `offset` (works for encryption and decryption alike). */
  private static ctrAt(key: Buffer, iv: Buffer, offset: number) {
    const counter = Buffer.from(iv);
    let carry = BigInt(Math.floor(offset / 16));
    for (let i = 15; i >= 0 && carry > 0n; i--) {
      const sum = BigInt(counter[i] ?? 0) + (carry & 0xffn);
      counter[i] = Number(sum & 0xffn);
      carry = (carry >> 8n) + (sum >> 8n);
    }
    const c = createCipheriv('aes-256-ctr', key, counter);
    const skip = offset % 16;
    if (skip) c.update(Buffer.alloc(skip));
    return c;
  }

  /**
   * Appends `body` at `offset`, never beyond `limit` bytes in total. Returns the new offset — also when the
   * stream fails part-way, so a client can resume from what was actually written (tus semantics).
   */
  async append(
    uploadId: string,
    offset: number,
    limit: number,
    body: AsyncIterable<Uint8Array>,
  ): Promise<{ offset: number; overflow: boolean; error?: unknown }> {
    const m = await this.material(uploadId);
    if (!m) throw new QuarantineKeyLost();
    const cipher = Quarantine.ctrAt(m.key, m.iv, offset);
    const fh = await open(this.path(uploadId), 'r+');
    let pos = offset;
    try {
      for await (const part of body) {
        const chunk = Buffer.from(part.buffer, part.byteOffset, part.byteLength);
        if (pos + chunk.length > limit) {
          const fits = chunk.subarray(0, limit - pos);
          if (fits.length) {
            await fh.write(cipher.update(fits), 0, fits.length, pos);
            pos += fits.length;
          }
          return { offset: pos, overflow: true };
        }
        await fh.write(cipher.update(chunk), 0, chunk.length, pos);
        pos += chunk.length;
      }
      return { offset: pos, overflow: false };
    } catch (error) {
      return { offset: pos, overflow: false, error };
    } finally {
      await fh.sync().catch(() => undefined);
      await fh.close();
    }
  }

  /** Decrypting read of the first `size` bytes. */
  async read(uploadId: string, size: number): Promise<() => AsyncIterable<Buffer>> {
    const m = await this.material(uploadId);
    if (!m) throw new QuarantineKeyLost();
    const file = this.path(uploadId);
    return async function* () {
      // CTR decryption is the same keystream XOR, so the positioned cipher serves both directions.
      const d = Quarantine.ctrAt(m.key, m.iv, 0);
      if (size === 0) return;
      for await (const chunk of createReadStream(file, { start: 0, end: size - 1 }))
        yield d.update(chunk as Buffer);
    };
  }

  async remove(uploadId: string) {
    await rm(this.path(uploadId), { force: true });
    await rm(this.stagingPath(uploadId), { force: true });
    await this.redis.del(this.keyName(uploadId));
  }
}

export class QuarantineKeyLost extends Error {
  constructor() {
    super('quarantine key expired or lost');
    this.name = 'QuarantineKeyLost';
  }
}
