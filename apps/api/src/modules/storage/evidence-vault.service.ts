import { Inject, Injectable } from '@nestjs/common';
import { createHash } from 'node:crypto';
import { createWriteStream } from 'node:fs';
import { Readable, Transform } from 'node:stream';
import { pipeline } from 'node:stream/promises';
import { uuidv7 } from '../../infra/ids';
import { encryptLvenc1, Lvenc1Error, openLvenc1 } from './lvenc1';
import {
  BlobStore,
  KeyService,
  ObjectMissing,
  PRIMARY_STORE,
  REPLICA_STORE,
  StoreUnavailable,
  type BackendName,
} from './ports';

export interface CheckRecord {
  storageObjectId: string;
  backend: BackendName;
  result: 'PASS' | 'FAIL' | 'UNAVAILABLE';
  scope: 'PLAINTEXT' | 'CIPHERTEXT';
  computedSha256: string | null;
  detail: string | null;
  durationMs: number;
}

export interface SealedObject {
  id: string;
  backend: BackendName;
  locator: string;
  isPrimary: boolean;
}

export interface SealResult {
  objects: SealedObject[];
  ciphertextSha256: string;
  ciphertextSize: number;
  dekWrapped: string;
  kekId: string;
  kekVersion: number;
  checks: CheckRecord[];
}

/** What the vault needs to know about a stored evidence object. */
export interface StoredEvidence {
  caseId: string;
  sha256: string;
  storage: Array<{
    id: string;
    backend: string;
    locator: string;
    isPrimary: boolean;
    ciphertextSha256: string;
    dekWrapped: string;
    quarantinedAt?: Date | null;
  }>;
}

async function sha256Of(source: AsyncIterable<Uint8Array>) {
  const h = createHash('sha256');
  for await (const chunk of source) h.update(chunk);
  return h.digest('hex');
}

const reasonOf = (e: unknown) =>
  e instanceof Lvenc1Error
    ? `LVENC1_${e.code}`
    : e instanceof ObjectMissing
      ? 'MISSING'
      : e instanceof StoreUnavailable
        ? 'UNAVAILABLE'
        : 'ERROR';

/**
 * Evidence at rest (spec §10): LVENC1 encryption under a per-object DEK wrapped by the case KEK, written to the
 * primary (IPFS) and the replica (S3), and read back before anything is recorded. Reads verify the full object
 * (authenticated decryption + plaintext SHA-256) before a single byte is served, falling back to the replica.
 */
@Injectable()
export class EvidenceVault {
  constructor(
    @Inject(PRIMARY_STORE) private readonly primary: BlobStore,
    @Inject(REPLICA_STORE) private readonly replica: BlobStore,
    private readonly keys: KeyService,
  ) {}

  private store(backend: string) {
    if (backend === this.primary.backend) return this.primary;
    if (backend === this.replica.backend) return this.replica;
    throw new Error(`unknown backend ${backend}`);
  }

  async ready() {
    await Promise.all([this.primary.ready(), this.replica.ready()]);
  }

  /**
   * Encrypt → put primary (pinned, replicated) → put replica → read back both (ciphertext SHA-256) and fully
   * decrypt + re-hash the primary copy. Throws if any step fails; nothing is recorded by the caller in that case.
   */
  async seal(input: {
    caseId: string;
    plaintext: () => AsyncIterable<Uint8Array>;
    plainSha256: string;
    plainSize: number;
    stagingFile: string;
  }): Promise<SealResult> {
    const dk = await this.keys.newDataKey(input.caseId);
    try {
      const ctHash = createHash('sha256');
      let ctSize = 0;
      await pipeline(
        Readable.from(
          encryptLvenc1(input.plaintext(), dk.dek, {
            kekId: dk.kekId,
            kekVersion: dk.kekVersion,
            dekWrapped: dk.wrapped,
            plainSha256: input.plainSha256,
            plainSize: input.plainSize,
          }),
        ),
        new Transform({
          transform(chunk: Buffer, _enc, done) {
            ctHash.update(chunk);
            ctSize += chunk.length;
            done(null, chunk);
          },
        }),
        createWriteStream(input.stagingFile, { mode: 0o600 }),
      );
      const ciphertextSha256 = ctHash.digest('hex');

      const primaryId = uuidv7();
      const replicaId = uuidv7();
      const cid = await this.primary.put(input.stagingFile, ctSize, '');
      const key = await this.replica.put(
        input.stagingFile,
        ctSize,
        `sha256/${input.plainSha256}/${replicaId}.lvenc`,
      );

      const checks: CheckRecord[] = [];
      // Primary: full authenticated decrypt + plaintext re-hash.
      checks.push(
        await this.checkPlaintext(this.primary, primaryId, cid, dk.dek, input.plainSha256),
      );
      // Replica: ciphertext SHA-256 (no decryption needed to prove it holds the same bytes).
      const t0 = Date.now();
      const replicaSha = await sha256Of(await this.replica.get(key));
      checks.push({
        storageObjectId: replicaId,
        backend: this.replica.backend,
        result: replicaSha === ciphertextSha256 ? 'PASS' : 'FAIL',
        scope: 'CIPHERTEXT',
        computedSha256: replicaSha,
        detail: replicaSha === ciphertextSha256 ? null : 'CIPHERTEXT_MISMATCH',
        durationMs: Date.now() - t0,
      });
      const primarySha = await sha256Of(await this.primary.get(cid));
      if (primarySha !== ciphertextSha256 || checks.some((c) => c.result !== 'PASS'))
        throw new ReadBackFailed(checks);

      return {
        objects: [
          { id: primaryId, backend: this.primary.backend, locator: cid, isPrimary: true },
          { id: replicaId, backend: this.replica.backend, locator: key, isPrimary: false },
        ],
        ciphertextSha256,
        ciphertextSize: ctSize,
        dekWrapped: dk.wrapped,
        kekId: dk.kekId,
        kekVersion: dk.kekVersion,
        checks,
      };
    } finally {
      dk.dek.fill(0);
    }
  }

  private async checkPlaintext(
    store: BlobStore,
    storageObjectId: string,
    locator: string,
    dek: Buffer,
    expectedSha: string,
  ): Promise<CheckRecord> {
    const t0 = Date.now();
    const base = { storageObjectId, backend: store.backend, scope: 'PLAINTEXT' as const };
    try {
      const s = await openLvenc1(await store.get(locator));
      if (s.header.plainSha256 !== expectedSha)
        return {
          ...base,
          result: 'FAIL',
          computedSha256: null,
          detail: 'HEADER_HASH_MISMATCH',
          durationMs: Date.now() - t0,
        };
      const computed = await sha256Of(s.plaintext(dek));
      const ok = computed === expectedSha;
      return {
        ...base,
        result: ok ? 'PASS' : 'FAIL',
        computedSha256: computed,
        detail: ok ? null : 'PLAINTEXT_MISMATCH',
        durationMs: Date.now() - t0,
      };
    } catch (e) {
      return {
        ...base,
        result: e instanceof StoreUnavailable ? 'UNAVAILABLE' : 'FAIL',
        computedSha256: null,
        detail: reasonOf(e),
        durationMs: Date.now() - t0,
      };
    }
  }

  /** Full verification of every stored copy (decrypt + re-hash). The DEK is unwrapped by the caller's policy. */
  async verifyAll(ev: StoredEvidence, dek: Buffer): Promise<CheckRecord[]> {
    const out: CheckRecord[] = [];
    for (const so of ordered(ev.storage))
      out.push(
        await this.checkPlaintext(this.store(so.backend), so.id, so.locator, dek, ev.sha256),
      );
    return out;
  }

  /**
   * Verify-then-stream: the first copy (primary, then replica) that fully verifies is streamed in a second pass.
   * Returns the checks made either way; `stream` is null when no copy verified. The stream zeroises the DEK when
   * it ends; if there is no stream the DEK is zeroised before returning.
   */
  async openVerified(
    ev: StoredEvidence,
    dek: Buffer,
  ): Promise<{
    checks: CheckRecord[];
    served: SealedObject | null;
    stream: AsyncIterable<Buffer> | null;
  }> {
    const checks: CheckRecord[] = [];
    for (const so of ordered(ev.storage)) {
      const store = this.store(so.backend);
      const check = await this.checkPlaintext(store, so.id, so.locator, dek, ev.sha256);
      checks.push(check);
      if (check.result !== 'PASS') continue;
      const opened = await openLvenc1(await store.get(so.locator)).catch(() => null);
      if (!opened) continue;
      const plaintext = opened.plaintext(dek);
      const stream = (async function* () {
        try {
          yield* plaintext;
        } finally {
          dek.fill(0);
        }
      })();
      return {
        checks,
        served: { id: so.id, backend: store.backend, locator: so.locator, isPrimary: so.isPrimary },
        stream,
      };
    }
    dek.fill(0);
    return { checks, served: null, stream: null };
  }
}

export class ReadBackFailed extends Error {
  constructor(readonly checks: CheckRecord[]) {
    super('read-back verification failed');
    this.name = 'ReadBackFailed';
  }
}

/** Primary first; quarantined copies (spec §17: kept, never read again) are skipped. */
const ordered = <T extends { isPrimary: boolean; quarantinedAt?: Date | null }>(xs: T[]) =>
  xs.filter((x) => !x.quarantinedAt).sort((a, b) => Number(b.isPrimary) - Number(a.isPrimary));
