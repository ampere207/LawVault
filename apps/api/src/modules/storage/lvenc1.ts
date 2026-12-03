/**
 * LVENC1 — streaming, chunked AES-256-GCM envelope format for evidence at rest (spec §10.2).
 *
 *   u32BE(headerLength) ‖ header (RFC 8785 JSON) ‖ chunk₀ ‖ … ‖ chunkₙ₋₁
 *   chunkᵢ = AES-256-GCM(DEK, nonce = noncePrefix(8) ‖ u32BE(i), aad = SHA-256(header) ‖ u32BE(i) ‖ lastFlag)
 *            → ciphertext ‖ tag(16)
 *
 * The chunk index in the nonce and AAD prevents reordering; the last-chunk flag plus the declared plainSize
 * prevent truncation and extension; binding the header hash into every chunk prevents header swaps. The DEK is
 * supplied by the caller (Vault Transit) and never appears in the output except wrapped.
 */
import canonicalize from 'canonicalize';
import { createCipheriv, createDecipheriv, createHash, randomBytes } from 'node:crypto';

export const LVENC1_CHUNK = 4 * 1024 * 1024;
const TAG = 16;
const MAX_HEADER = 64 * 1024;

export interface Lvenc1Header {
  fmt: 'LVENC1';
  alg: 'AES-256-GCM';
  chunk: number;
  kekId: string;
  kekVersion: number;
  dekWrapped: string;
  noncePrefix: string;
  plainSha256: string;
  plainSize: number;
}

export class Lvenc1Error extends Error {
  constructor(readonly code: 'FORMAT' | 'AUTH' | 'TRUNCATED' | 'TRAILING' | 'HASH') {
    super(`LVENC1 ${code}`);
    this.name = 'Lvenc1Error';
  }
}

const u32 = (n: number) => {
  const b = Buffer.alloc(4);
  b.writeUInt32BE(n);
  return b;
};

export const chunkCount = (h: Pick<Lvenc1Header, 'plainSize' | 'chunk'>) =>
  Math.max(1, Math.ceil(h.plainSize / h.chunk));

function nonce(h: Lvenc1Header, i: number) {
  return Buffer.concat([Buffer.from(h.noncePrefix, 'base64'), u32(i)]);
}
function aad(headerHash: Buffer, i: number, last: boolean) {
  return Buffer.concat([headerHash, u32(i), Buffer.from([last ? 1 : 0])]);
}

/** Re-chunks a byte stream into fixed-size blocks (the last one may be shorter or empty). */
async function* blocks(source: AsyncIterable<Uint8Array>, size: number): AsyncGenerator<Buffer> {
  let pending: Buffer[] = [];
  let length = 0;
  for await (const part of source) {
    let buf = Buffer.from(part.buffer, part.byteOffset, part.byteLength);
    while (buf.length > 0) {
      const take = Math.min(size - length, buf.length);
      pending.push(buf.subarray(0, take));
      length += take;
      buf = buf.subarray(take);
      if (length === size) {
        yield Buffer.concat(pending, size);
        pending = [];
        length = 0;
      }
    }
  }
  if (length > 0) yield Buffer.concat(pending, length);
}

/**
 * Encrypts a plaintext stream whose size and SHA-256 are already known (they go in the header). The plaintext is
 * re-hashed while encrypting; if it differs from the header the generator throws and the output must be discarded.
 */
export async function* encryptLvenc1(
  source: AsyncIterable<Uint8Array>,
  dek: Buffer,
  meta: Omit<Lvenc1Header, 'fmt' | 'alg' | 'noncePrefix' | 'chunk'> & { chunk?: number },
): AsyncGenerator<Buffer> {
  if (dek.length !== 32) throw new Lvenc1Error('FORMAT');
  const header: Lvenc1Header = {
    fmt: 'LVENC1',
    alg: 'AES-256-GCM',
    chunk: meta.chunk ?? LVENC1_CHUNK,
    kekId: meta.kekId,
    kekVersion: meta.kekVersion,
    dekWrapped: meta.dekWrapped,
    noncePrefix: randomBytes(8).toString('base64'),
    plainSha256: meta.plainSha256,
    plainSize: meta.plainSize,
  };
  const headerBytes = Buffer.from(canonicalize(header) ?? '', 'utf8');
  const headerHash = createHash('sha256').update(headerBytes).digest();
  yield Buffer.concat([u32(headerBytes.length), headerBytes]);

  const n = chunkCount(header);
  const hash = createHash('sha256');
  let i = 0;
  let seen = 0;
  const seal = (plain: Buffer, index: number) => {
    const c = createCipheriv('aes-256-gcm', dek, nonce(header, index));
    c.setAAD(aad(headerHash, index, index === n - 1));
    return Buffer.concat([c.update(plain), c.final(), c.getAuthTag()]);
  };
  for await (const block of blocks(source, header.chunk)) {
    if (i >= n) throw new Lvenc1Error('HASH');
    hash.update(block);
    seen += block.length;
    yield seal(block, i);
    i++;
  }
  if (i === 0 && n === 1) {
    yield seal(Buffer.alloc(0), 0); // empty file: one empty, authenticated last chunk
    i = 1;
  }
  if (i !== n || seen !== header.plainSize || hash.digest('hex') !== header.plainSha256)
    throw new Lvenc1Error('HASH');
}

/** Exact-length reads over an async byte stream. */
class Reader {
  private buf = Buffer.alloc(0);
  private readonly it: AsyncIterator<Uint8Array>;
  private done = false;
  constructor(source: AsyncIterable<Uint8Array>) {
    this.it = source[Symbol.asyncIterator]();
  }
  /** Reads exactly n bytes, or fewer only at end of stream. */
  async read(n: number): Promise<Buffer> {
    while (this.buf.length < n && !this.done) {
      const r = await this.it.next();
      if (r.done) this.done = true;
      else this.buf = Buffer.concat([this.buf, r.value]);
    }
    const out = this.buf.subarray(0, n);
    this.buf = this.buf.subarray(out.length);
    return out;
  }
  async atEnd(): Promise<boolean> {
    return (await this.read(1)).length === 0;
  }
}

export interface Lvenc1Stream {
  header: Lvenc1Header;
  /** Decrypts and authenticates every chunk; throws {@link Lvenc1Error} on any tampering. */
  plaintext: (dek: Buffer) => AsyncGenerator<Buffer>;
}

export async function openLvenc1(source: AsyncIterable<Uint8Array>): Promise<Lvenc1Stream> {
  const r = new Reader(source);
  const lenBytes = await r.read(4);
  if (lenBytes.length < 4) throw new Lvenc1Error('FORMAT');
  const len = lenBytes.readUInt32BE(0);
  if (len === 0 || len > MAX_HEADER) throw new Lvenc1Error('FORMAT');
  const headerBytes = await r.read(len);
  if (headerBytes.length < len) throw new Lvenc1Error('TRUNCATED');
  let header: Lvenc1Header;
  try {
    header = JSON.parse(headerBytes.toString('utf8')) as Lvenc1Header;
  } catch {
    throw new Lvenc1Error('FORMAT');
  }
  if (
    header.fmt !== 'LVENC1' ||
    header.alg !== 'AES-256-GCM' ||
    !Number.isInteger(header.chunk) ||
    header.chunk <= 0 ||
    !Number.isSafeInteger(header.plainSize) ||
    header.plainSize < 0 ||
    Buffer.from(header.noncePrefix ?? '', 'base64').length !== 8
  )
    throw new Lvenc1Error('FORMAT');
  const headerHash = createHash('sha256').update(headerBytes).digest();
  const n = chunkCount(header);

  async function* plaintext(dek: Buffer): AsyncGenerator<Buffer> {
    const hash = createHash('sha256');
    let size = 0;
    for (let i = 0; i < n; i++) {
      const last = i === n - 1;
      const plainLen = last ? header.plainSize - header.chunk * (n - 1) : header.chunk;
      const block = await r.read(plainLen + TAG);
      if (block.length < plainLen + TAG) throw new Lvenc1Error('TRUNCATED');
      const d = createDecipheriv('aes-256-gcm', dek, nonce(header, i));
      d.setAAD(aad(headerHash, i, last));
      d.setAuthTag(block.subarray(plainLen));
      let out: Buffer;
      try {
        out = Buffer.concat([d.update(block.subarray(0, plainLen)), d.final()]);
      } catch {
        throw new Lvenc1Error('AUTH');
      }
      hash.update(out);
      size += out.length;
      yield out;
    }
    if (!(await r.atEnd())) throw new Lvenc1Error('TRAILING');
    if (size !== header.plainSize || hash.digest('hex') !== header.plainSha256)
      throw new Lvenc1Error('HASH');
  }

  return { header, plaintext };
}
