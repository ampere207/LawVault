import { Logger } from '@nestjs/common';
import { kekIdFor, KeyService, type DataKey } from './ports';

/**
 * Envelope keys with Vault Transit (spec §10.3): one KEK per case (`case-<id>`, aes256-gcm96, not exportable).
 * New DEKs come from `datakey/wrapped`, so Vault never hands out a DEK without its wrapped form being recorded
 * first; the plaintext is obtained through `decrypt`, the same path used at access time.
 */
export class VaultKeyService extends KeyService {
  private readonly log = new Logger('VaultKeyService');
  private mountReady?: Promise<void>;
  private readonly keysReady = new Map<string, Promise<void>>();

  constructor(
    private readonly addr: string,
    private readonly token: string,
    private readonly mount = 'transit',
  ) {
    super();
  }

  private async call(method: string, path: string, body?: unknown) {
    const res = await fetch(`${this.addr}/v1/${path}`, {
      method,
      headers: { 'X-Vault-Token': this.token, 'Content-Type': 'application/json' },
      body: body === undefined ? undefined : JSON.stringify(body),
      signal: AbortSignal.timeout(10_000),
    });
    const text = await res.text();
    // Never include the response body in errors: it may carry key material.
    if (!res.ok && res.status !== 404)
      throw new Error(`Vault ${method} ${path} failed: ${res.status}`);
    return { status: res.status, json: text ? (JSON.parse(text) as Record<string, unknown>) : {} };
  }

  private ensureMount() {
    this.mountReady ??= (async () => {
      const mounts = await this.call('GET', 'sys/mounts');
      const data = (mounts.json['data'] ?? mounts.json) as Record<string, unknown>;
      if (!(`${this.mount}/` in data)) {
        await this.call('POST', `sys/mounts/${this.mount}`, { type: 'transit' });
        this.log.log(`enabled transit engine at ${this.mount}/`);
      }
    })().catch((e: unknown) => {
      this.mountReady = undefined;
      throw e;
    });
    return this.mountReady;
  }

  private ensureKey(caseId: string) {
    const name = `case-${caseId}`;
    let p = this.keysReady.get(name);
    if (!p) {
      p = (async () => {
        await this.ensureMount();
        const existing = await this.call('GET', `${this.mount}/keys/${name}`);
        if (existing.status === 404)
          await this.call('POST', `${this.mount}/keys/${name}`, {
            type: 'aes256-gcm96',
            exportable: false,
            allow_plaintext_backup: false,
          });
      })().catch((e: unknown) => {
        this.keysReady.delete(name);
        throw e;
      });
      this.keysReady.set(name, p);
    }
    return p;
  }

  async newDataKey(caseId: string): Promise<DataKey> {
    await this.ensureKey(caseId);
    const r = await this.call('POST', `${this.mount}/datakey/wrapped/case-${caseId}`, {
      bits: 256,
    });
    const wrapped = (r.json['data'] as { ciphertext?: string } | undefined)?.ciphertext;
    const version = /^vault:v(\d+):/.exec(wrapped ?? '')?.[1];
    if (!wrapped || !version) throw new Error('Vault datakey: unexpected response');
    const dek = await this.unwrap(caseId, wrapped);
    return { dek, wrapped, kekId: kekIdFor(caseId), kekVersion: Number(version) };
  }

  async unwrap(caseId: string, wrapped: string): Promise<Buffer> {
    const r = await this.call('POST', `${this.mount}/decrypt/case-${caseId}`, {
      ciphertext: wrapped,
    });
    if (r.status === 404) throw new Error('Vault decrypt: key not found');
    const b64 = (r.json['data'] as { plaintext?: string } | undefined)?.plaintext;
    const dek = Buffer.from(b64 ?? '', 'base64');
    if (dek.length !== 32) throw new Error('Vault decrypt: unexpected key length');
    return dek;
  }
}
