import { createKeccak, createRIPEMD160, createSHA1, createSHA256 } from 'hash-wasm';

/**
 * OpenTimestamps `.ots` reader and Bitcoin check for the browser, after python-opentimestamps (core/op.py,
 * notary.py, timestamp.py, serialize.py). It must agree with the API codec (apps/api/.../anchoring/ots.ts) on
 * packages/contracts/test-vectors/ots.json.
 *
 * A Bitcoin attestation says: the message at this point of the path equals the Merkle root in the header of block
 * N. Checking it needs that header from somewhere other than LawVault; `checkBitcoinAttestation` compares the
 * 80-byte header with the folded message byte for byte (the header holds the root in internal byte order).
 */

export class OtsError extends Error {
  override readonly name = 'OtsError';
}

const FILE_MAGIC = hex('004f70656e54696d657374616d7073000050726f6f6600bf89e2e884e89294');
const PENDING_TAG = '83dfe30d2ef90c8e';
const BITCOIN_TAG = '0588960d73d71901';
const MAX_RESULT = 4096;
const MAX_PAYLOAD = 8192;
const MAX_DEPTH = 256;
const APPEND = 0xf0;
const PREPEND = 0xf1;

export type OtsAttestation =
  | { kind: 'pending'; uri: string }
  | { kind: 'bitcoin'; height: number }
  | { kind: 'unknown'; tag: string };

export interface OtsTimestamp {
  msg: Uint8Array;
  attestations: OtsAttestation[];
  ops: Array<{ tag: number; arg?: Uint8Array; stamp: OtsTimestamp }>;
}

export function hex(s: string): Uint8Array {
  if (s.length % 2 || /[^0-9a-f]/i.test(s)) throw new OtsError('bad hex');
  const out = new Uint8Array(s.length / 2);
  for (let i = 0; i < out.length; i++) out[i] = parseInt(s.slice(2 * i, 2 * i + 2), 16);
  return out;
}
export const toHex = (b: Uint8Array) => [...b].map((x) => x.toString(16).padStart(2, '0')).join('');
const concat = (...p: Uint8Array[]) => {
  const out = new Uint8Array(p.reduce((n, x) => n + x.length, 0));
  let i = 0;
  for (const x of p) {
    out.set(x, i);
    i += x.length;
  }
  return out;
};
const equal = (a: Uint8Array, b: Uint8Array) =>
  a.length === b.length && a.every((x, i) => x === b[i]);

type Hasher = { init(): unknown; update(d: Uint8Array): unknown; digest(f: 'binary'): Uint8Array };
const digestWith = async (make: () => Promise<Hasher>, m: Uint8Array) => {
  const h = await make();
  h.init();
  h.update(m);
  return h.digest('binary');
};
const UNARY: Record<number, (m: Uint8Array) => Promise<Uint8Array>> = {
  0x02: (m) => digestWith(createSHA1, m),
  0x03: (m) => digestWith(createRIPEMD160, m),
  0x08: (m) => digestWith(createSHA256, m),
  0x67: (m) => digestWith(() => createKeccak(256), m),
  0xf2: async (m) => Uint8Array.from(m).reverse(),
  0xf3: async (m) => new TextEncoder().encode(toHex(m)),
};

async function applyOp(tag: number, arg: Uint8Array | undefined, msg: Uint8Array) {
  if (msg.length > MAX_RESULT) throw new OtsError('message too long');
  let out: Uint8Array;
  if (tag === APPEND || tag === PREPEND) {
    if (!arg?.length) throw new OtsError('binary op without argument');
    out = tag === APPEND ? concat(msg, arg) : concat(arg, msg);
  } else {
    const f = UNARY[tag];
    if (!f) throw new OtsError(`unknown op 0x${tag.toString(16)}`);
    out = await f(msg);
  }
  if (out.length === 0 || out.length > MAX_RESULT) throw new OtsError('op result length');
  return out;
}

class Reader {
  private i = 0;
  private readonly b: Uint8Array;
  constructor(b: Uint8Array) {
    this.b = b;
  }
  byte() {
    const v = this.b[this.i];
    if (v === undefined) throw new OtsError('unexpected end of receipt');
    this.i++;
    return v;
  }
  bytes(n: number) {
    if (this.i + n > this.b.length) throw new OtsError('unexpected end of receipt');
    const out = this.b.slice(this.i, this.i + n);
    this.i += n;
    return out;
  }
  varuint() {
    let v = 0;
    let shift = 0;
    for (let k = 0; k < 9; k++) {
      const b = this.byte();
      v += (b & 0x7f) * 2 ** shift;
      if (!(b & 0x80)) return v;
      shift += 7;
    }
    throw new OtsError('varuint too long');
  }
  varbytes(max: number, min = 0) {
    const n = this.varuint();
    if (n > max || n < min) throw new OtsError('varbytes length out of range');
    return this.bytes(n);
  }
  eof() {
    return this.i === this.b.length;
  }
}

function readAttestation(r: Reader): OtsAttestation {
  const tag = toHex(r.bytes(8));
  const p = new Reader(r.varbytes(MAX_PAYLOAD));
  if (tag === PENDING_TAG) {
    const uri = String.fromCharCode(...p.varbytes(1000));
    if (!/^[A-Za-z0-9\-._/:]+$/.test(uri) || !p.eof())
      throw new OtsError('bad pending attestation');
    return { kind: 'pending', uri };
  }
  if (tag === BITCOIN_TAG) {
    const height = p.varuint();
    if (height > 2 ** 32 - 1 || !p.eof()) throw new OtsError('bad bitcoin attestation');
    return { kind: 'bitcoin', height };
  }
  return { kind: 'unknown', tag };
}

async function readTimestamp(r: Reader, msg: Uint8Array, depth: number): Promise<OtsTimestamp> {
  if (depth <= 0) throw new OtsError('receipt nests too deep');
  const t: OtsTimestamp = { msg, attestations: [], ops: [] };
  const take = async (tag: number) => {
    if (tag === 0x00) {
      t.attestations.push(readAttestation(r));
      return;
    }
    let arg: Uint8Array | undefined;
    if (tag === APPEND || tag === PREPEND) arg = r.varbytes(MAX_RESULT, 1);
    else if (!UNARY[tag]) throw new OtsError(`unknown op 0x${tag.toString(16)}`);
    const stamp = await readTimestamp(r, await applyOp(tag, arg, msg), depth - 1);
    t.ops.push(arg ? { tag, arg, stamp } : { tag, stamp });
  };
  let tag = r.byte();
  while (tag === 0xff) {
    await take(r.byte());
    tag = r.byte();
  }
  await take(tag);
  return t;
}

/** Parses a serialized timestamp committing to `msg` (what the API stores as the receipt). */
export async function parseOtsTimestamp(bytes: Uint8Array, msg: Uint8Array) {
  const r = new Reader(bytes);
  const t = await readTimestamp(r, msg, MAX_DEPTH);
  if (!r.eof()) throw new OtsError('trailing bytes after receipt');
  return t;
}

/** Parses a detached `.ots` file (header, file-hash op, digest, timestamp). Only SHA-256 file hashes are used here. */
export async function parseOtsFile(file: Uint8Array) {
  if (file.length < FILE_MAGIC.length || !equal(file.slice(0, FILE_MAGIC.length), FILE_MAGIC))
    throw new OtsError('not an .ots file');
  const r = new Reader(file);
  r.bytes(FILE_MAGIC.length);
  if (r.varuint() !== 1) throw new OtsError('unsupported .ots version');
  if (r.byte() !== 0x08) throw new OtsError('file hash is not SHA-256');
  const digest = r.bytes(32);
  const timestamp = await readTimestamp(r, digest, MAX_DEPTH);
  if (!r.eof()) throw new OtsError('trailing bytes after receipt');
  return { digest, timestamp };
}

/** Every Bitcoin attestation in the receipt, with the message the path folds to at that point. */
export function bitcoinAttestations(t: OtsTimestamp): Array<{ height: number; msg: Uint8Array }> {
  const out: Array<{ height: number; msg: Uint8Array }> = [];
  const walk = (n: OtsTimestamp) => {
    for (const a of n.attestations)
      if (a.kind === 'bitcoin') out.push({ height: a.height, msg: n.msg });
    for (const o of n.ops) walk(o.stamp);
  };
  walk(t);
  return out.sort((a, b) => a.height - b.height);
}

export const pendingCalendars = (t: OtsTimestamp): string[] => {
  const out: string[] = [];
  const walk = (n: OtsTimestamp) => {
    for (const a of n.attestations) if (a.kind === 'pending') out.push(a.uri);
    for (const o of n.ops) walk(o.stamp);
  };
  walk(t);
  return out;
};

export interface BitcoinCheck {
  /** The folded message equals the Merkle root in this header. */
  matches: boolean;
  /** Block hash computed from the header (display byte order), to compare with the one the source named. */
  blockHash: string;
  /** Block time from the header (miner-set; Bitcoin allows it to be off by up to about two hours). */
  time: Date;
}

/** Compares a Bitcoin attestation's message with an 80-byte block header (hex, as Esplora's /header returns it). */
export async function checkBitcoinAttestation(
  msg: Uint8Array,
  headerHex: string,
): Promise<BitcoinCheck> {
  const header = hex(headerHex.trim());
  if (header.length !== 80) throw new OtsError('a block header is 80 bytes');
  const merkleRoot = header.slice(36, 68);
  const time = new Date(
    ((header[68] ?? 0) | ((header[69] ?? 0) << 8) | ((header[70] ?? 0) << 16)) * 1000 +
      (header[71] ?? 0) * 2 ** 24 * 1000,
  );
  const once = await digestWith(createSHA256, header);
  const twice = await digestWith(createSHA256, once);
  return {
    matches: msg.length === 32 && equal(msg, merkleRoot),
    blockHash: toHex(twice.reverse()),
    time,
  };
}
