import { createCipheriv, createDecipheriv, createHash, randomBytes } from 'node:crypto';
import { readFile } from 'node:fs/promises';
import {
  BlobStore,
  kekIdFor,
  KeyService,
  ObjectMissing,
  StoreUnavailable,
  type BackendName,
  type DataKey,
} from './ports';

/**
 * In-process fakes for tests (STORAGE_MODE=memory). They keep the same contracts as the live adapters — wrapped
 * DEKs, content addressing, unavailability — and add hooks to simulate tampering and outages. Refused in
 * production by the storage module.
 */
export class MemoryKeyService extends KeyService {
  private readonly keks = new Map<string, Buffer>();
  unwrapCalls = 0;

  private kek(caseId: string) {
    let k = this.keks.get(caseId);
    if (!k) this.keks.set(caseId, (k = randomBytes(32)));
    return k;
  }

  newDataKey(caseId: string): Promise<DataKey> {
    const dek = randomBytes(32);
    const iv = randomBytes(12);
    const c = createCipheriv('aes-256-gcm', this.kek(caseId), iv);
    const sealed = Buffer.concat([iv, c.update(dek), c.final(), c.getAuthTag()]);
    return Promise.resolve({
      dek,
      wrapped: `vault:v1:${sealed.toString('base64')}`,
      kekId: kekIdFor(caseId),
      kekVersion: 1,
    });
  }

  unwrap(caseId: string, wrapped: string): Promise<Buffer> {
    this.unwrapCalls++;
    const raw = Buffer.from(wrapped.replace(/^vault:v1:/, ''), 'base64');
    const d = createDecipheriv('aes-256-gcm', this.kek(caseId), raw.subarray(0, 12));
    d.setAuthTag(raw.subarray(raw.length - 16));
    return Promise.resolve(Buffer.concat([d.update(raw.subarray(12, raw.length - 16)), d.final()]));
  }
}

export class MemoryStore extends BlobStore {
  readonly objects = new Map<string, Buffer>();
  /** When true, every call fails as if the backend were down. */
  down = false;

  constructor(readonly backend: BackendName) {
    super();
  }

  ready(): Promise<void> {
    return this.down
      ? Promise.reject(new StoreUnavailable(this.backend, 'down'))
      : Promise.resolve();
  }

  async put(file: string, _size: number, key: string): Promise<string> {
    if (this.down) throw new StoreUnavailable(this.backend, 'down');
    const bytes = await readFile(file);
    const locator =
      this.backend === 'IPFS'
        ? `bafkfake${createHash('sha256').update(bytes).digest('hex').slice(0, 40)}`
        : key;
    this.objects.set(locator, bytes);
    return locator;
  }

  get(locator: string): Promise<AsyncIterable<Uint8Array>> {
    const bytes = this.objects.get(locator);
    if (this.down) return Promise.reject(new StoreUnavailable(this.backend, 'down'));
    if (!bytes) return Promise.reject(new ObjectMissing(this.backend));
    return Promise.resolve(
      (async function* () {
        for (let i = 0; i < bytes.length; i += 65_536) yield bytes.subarray(i, i + 65_536);
        if (bytes.length === 0) yield Buffer.alloc(0);
      })(),
    );
  }

  stat(locator: string): Promise<void> {
    if (this.down) return Promise.reject(new StoreUnavailable(this.backend, 'down'));
    return this.objects.has(locator)
      ? Promise.resolve()
      : Promise.reject(new ObjectMissing(this.backend));
  }

  /** Test hook: flip one byte of every stored object (or of one locator). */
  tamper(locator?: string) {
    for (const [k, v] of this.objects)
      if (!locator || k === locator) {
        const copy = Buffer.from(v);
        copy[copy.length - 20] = (copy[copy.length - 20] ?? 0) ^ 0xff;
        this.objects.set(k, copy);
      }
  }
}
