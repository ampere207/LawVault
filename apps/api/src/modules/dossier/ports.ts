import { Logger } from '@nestjs/common';
import {
  createHash,
  createPublicKey,
  generateKeyPairSync,
  sign,
  type KeyObject,
} from 'node:crypto';
import { Problem } from '../../common/problem';

export interface Rendered {
  pdf: Buffer;
  /** SHA-256 (DER) of the certificate behind the PDF's PAdES signature. */
  signerCertSha256: string;
}

/** Turns a dossier model into a signed PDF (the AI service's Typst + pyHanko renderer, spec §15.1). */
export abstract class DocRenderer {
  abstract render(model: Record<string, unknown>, qrUrl: string): Promise<Rendered>;
}

const unavailable = () =>
  new Problem(
    503,
    'RENDERER_UNAVAILABLE',
    'Dossier renderer unavailable',
    'The PDF renderer could not be reached. Nothing was generated; try again later.',
  );

export class HttpDocRenderer extends DocRenderer {
  private readonly log = new Logger('DocRenderer');

  constructor(
    private readonly url: string,
    private readonly token: string,
  ) {
    super();
  }

  async render(model: Record<string, unknown>, qrUrl: string): Promise<Rendered> {
    let res: Response;
    try {
      res = await fetch(`${this.url.replace(/\/$/, '')}/dossier/render`, {
        method: 'POST',
        headers: { 'content-type': 'application/json', 'x-lv-service-token': this.token },
        body: JSON.stringify({ model, qrUrl }),
        signal: AbortSignal.timeout(90_000),
      });
    } catch (e) {
      this.log.warn(`renderer unreachable (${(e as Error).name})`);
      throw unavailable();
    }
    // The body of an error is never logged or passed on: it could only ever echo case content.
    if (res.status === 422) throw new Error('dossier model rejected by the renderer template');
    if (!res.ok) {
      this.log.warn(`renderer answered HTTP ${res.status}`);
      throw unavailable();
    }
    const cert = res.headers.get('x-lv-signer-cert-sha256') ?? '';
    if (!/^[0-9a-f]{64}$/.test(cert))
      throw new Error('renderer did not name its signing certificate');
    const pdf = Buffer.from(await res.arrayBuffer());
    if (!pdf.subarray(0, 5).equals(Buffer.from('%PDF-')))
      throw new Error('renderer returned no PDF');
    return { pdf, signerCertSha256: cert };
  }
}

/**
 * Tests and AI-less dev only: a stand-in "PDF" that carries the model as text, so tests can see what would be
 * printed. It is not a valid PDF and carries no PAdES signature.
 */
export class TextDocRenderer extends DocRenderer {
  render(model: Record<string, unknown>, qrUrl: string): Promise<Rendered> {
    const body = `%PDF-1.7\n% LawVault test render (not a real PDF)\n% QR ${qrUrl}\n${JSON.stringify(model, null, 1)}\n%%EOF\n`;
    return Promise.resolve({
      pdf: Buffer.from(body, 'utf8'),
      signerCertSha256: createHash('sha256').update('lawvault-test-signer').digest('hex'),
    });
  }
}

export interface PublicKey {
  kid: string;
  /** Raw 32-byte Ed25519 key, base64url. */
  publicKey: string;
}

/** Ed25519 key that signs dossier manifests (spec §15.2). */
export abstract class DossierSigner {
  abstract sign(data: Buffer): Promise<{ signature: string; kid: string }>;
  abstract publicKey(): Promise<PublicKey>;
}

export const kidOf = (raw: Buffer) => createHash('sha256').update(raw).digest('hex').slice(0, 16);

/** Memory mode (tests, Vault-less dev): an ephemeral key, gone on restart. */
export class LocalDossierSigner extends DossierSigner {
  private readonly key: KeyObject = generateKeyPairSync('ed25519').privateKey;
  private readonly raw = createPublicKey(this.key)
    .export({ format: 'der', type: 'spki' })
    .subarray(-32);

  sign(data: Buffer) {
    return Promise.resolve({
      signature: sign(null, data, this.key).toString('base64url'),
      kid: kidOf(this.raw),
    });
  }

  publicKey() {
    return Promise.resolve({ kid: kidOf(this.raw), publicKey: this.raw.toString('base64url') });
  }
}

/**
 * Vault Transit ed25519 key `lawvault-dossier` (not exportable): the private key never leaves Vault. Signing is
 * version-pinned to the key's latest version; a rotation produces a new kid.
 */
export class VaultDossierSigner extends DossierSigner {
  static readonly KEY = 'lawvault-dossier';
  private ready?: Promise<PublicKey>;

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
    // Never include the response body in errors.
    if (!res.ok && res.status !== 404)
      throw new Error(`Vault ${method} ${path} failed: ${res.status}`);
    return { status: res.status, json: text ? (JSON.parse(text) as Record<string, unknown>) : {} };
  }

  publicKey(): Promise<PublicKey> {
    this.ready ??= (async () => {
      const path = `${this.mount}/keys/${VaultDossierSigner.KEY}`;
      let r = await this.call('GET', path);
      if (r.status === 404) {
        await this.call('POST', path, { type: 'ed25519', exportable: false });
        r = await this.call('GET', path);
      }
      const data = r.json['data'] as
        { latest_version?: number; keys?: Record<string, { public_key?: string }> } | undefined;
      const v = String(data?.latest_version ?? '');
      const pub = Buffer.from(data?.keys?.[v]?.public_key ?? '', 'base64');
      if (pub.length !== 32) throw new Error('Vault dossier key: unexpected public key');
      return { kid: kidOf(pub), publicKey: pub.toString('base64url') };
    })().catch((e: unknown) => {
      this.ready = undefined;
      throw e;
    });
    return this.ready;
  }

  async sign(data: Buffer) {
    const pk = await this.publicKey();
    const r = await this.call('POST', `${this.mount}/sign/${VaultDossierSigner.KEY}`, {
      input: data.toString('base64'),
    });
    const sig = /^vault:v\d+:(.+)$/.exec(
      (r.json['data'] as { signature?: string } | undefined)?.signature ?? '',
    )?.[1];
    const raw = Buffer.from(sig ?? '', 'base64');
    if (raw.length !== 64) throw new Error('Vault dossier sign: unexpected response');
    return { signature: raw.toString('base64url'), kid: pk.kid };
  }
}
