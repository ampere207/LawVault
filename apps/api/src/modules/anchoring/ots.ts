import { createHash } from 'node:crypto';
import { getBytes, keccak256, ripemd160 } from 'ethers';

/**
 * Minimal OpenTimestamps codec and `ots upgrade`, after python-opentimestamps (core/op.py, notary.py,
 * timestamp.py, serialize.py). A calendar's first answer is a pending attestation; hours later the calendar can
 * return the path to a Bitcoin block header attestation, which we merge in. We read the block height from that
 * attestation but do not check it against a Bitcoin block header (no Bitcoin node here): `ots verify` does that.
 */

const PENDING_TAG = '83dfe30d2ef90c8e';
const BITCOIN_TAG = '0588960d73d71901';
const MAX_URI_LENGTH = 1000;
const URI_CHARS = /^[A-Za-z0-9\-._/:]+$/;
const MAX_PAYLOAD = 8192;
const MAX_RESULT = 4096;
const MAX_DEPTH = 256;
/** DetachedTimestampFile.HEADER_MAGIC, then major version 1 (one raw byte). */
export const OTS_FILE_MAGIC = Buffer.from(
  '004f70656e54696d657374616d7073000050726f6f6600bf89e2e884e89294',
  'hex',
);

export class OtsFormatError extends Error {
  override readonly name = 'OtsFormatError';
}

export type Attestation =
  | { kind: 'pending'; uri: string }
  | { kind: 'bitcoin'; height: number }
  | { kind: 'unknown'; tag: string; payload: Buffer };

export interface Op {
  tag: number;
  arg?: Buffer;
}

export interface Timestamp {
  msg: Buffer;
  attestations: Attestation[];
  ops: Array<{ op: Op; stamp: Timestamp }>;
}

const UNARY: Record<number, (m: Buffer) => Buffer> = {
  0x02: (m) => createHash('sha1').update(m).digest(),
  0x03: (m) => Buffer.from(getBytes(ripemd160(m))),
  0x08: (m) => createHash('sha256').update(m).digest(),
  0x67: (m) => Buffer.from(getBytes(keccak256(m))),
  0xf2: (m) => Buffer.from(m).reverse(),
  0xf3: (m) => Buffer.from(m.toString('hex'), 'ascii'),
};
const APPEND = 0xf0;
const PREPEND = 0xf1;

export function applyOp(op: Op, msg: Buffer): Buffer {
  if (msg.length > MAX_RESULT) throw new OtsFormatError('message too long');
  let out: Buffer;
  if (op.tag === APPEND || op.tag === PREPEND) {
    if (!op.arg?.length) throw new OtsFormatError('binary op without argument');
    out = op.tag === APPEND ? Buffer.concat([msg, op.arg]) : Buffer.concat([op.arg, msg]);
  } else {
    const f = UNARY[op.tag];
    if (!f) throw new OtsFormatError(`unknown op 0x${op.tag.toString(16)}`);
    out = f(msg);
  }
  if (out.length === 0 || out.length > MAX_RESULT) throw new OtsFormatError('op result length');
  return out;
}

class Reader {
  private i = 0;
  constructor(private readonly b: Buffer) {}
  byte(): number {
    const v = this.b[this.i];
    if (v === undefined) throw new OtsFormatError('unexpected end of receipt');
    this.i++;
    return v;
  }
  bytes(n: number): Buffer {
    if (this.i + n > this.b.length) throw new OtsFormatError('unexpected end of receipt');
    const out = this.b.subarray(this.i, this.i + n);
    this.i += n;
    return Buffer.from(out);
  }
  varuint(): number {
    let v = 0;
    let shift = 0;
    for (let k = 0; k < 9; k++) {
      const b = this.byte();
      v += (b & 0x7f) * 2 ** shift;
      if (!(b & 0x80)) return v;
      shift += 7;
    }
    throw new OtsFormatError('varuint too long');
  }
  varbytes(max: number, min = 0): Buffer {
    const n = this.varuint();
    if (n > max || n < min) throw new OtsFormatError('varbytes length out of range');
    return this.bytes(n);
  }
  eof(): boolean {
    return this.i === this.b.length;
  }
}

function varuint(n: number): Buffer {
  const out: number[] = [];
  do {
    let b = n % 128;
    n = Math.floor(n / 128);
    if (n > 0) b |= 0x80;
    out.push(b);
  } while (n > 0);
  return Buffer.from(out);
}
const varbytes = (b: Buffer) => Buffer.concat([varuint(b.length), b]);

function readAttestation(r: Reader): Attestation {
  const tag = r.bytes(8).toString('hex');
  const payload = r.varbytes(MAX_PAYLOAD);
  const p = new Reader(payload);
  if (tag === PENDING_TAG) {
    const uri = p.varbytes(MAX_URI_LENGTH).toString('latin1');
    if (!URI_CHARS.test(uri) || !p.eof()) throw new OtsFormatError('bad pending attestation');
    return { kind: 'pending', uri };
  }
  if (tag === BITCOIN_TAG) {
    const height = p.varuint();
    if (height > 2 ** 32 - 1 || !p.eof()) throw new OtsFormatError('bad bitcoin attestation');
    return { kind: 'bitcoin', height };
  }
  return { kind: 'unknown', tag, payload };
}

function writeAttestation(a: Attestation): Buffer {
  if (a.kind === 'pending')
    return Buffer.concat([
      Buffer.from(PENDING_TAG, 'hex'),
      varbytes(varbytes(Buffer.from(a.uri, 'latin1'))),
    ]);
  if (a.kind === 'bitcoin')
    return Buffer.concat([Buffer.from(BITCOIN_TAG, 'hex'), varbytes(varuint(a.height))]);
  return Buffer.concat([Buffer.from(a.tag, 'hex'), varbytes(a.payload)]);
}

function readOp(r: Reader, tag: number): Op {
  if (tag === APPEND || tag === PREPEND) return { tag, arg: r.varbytes(MAX_RESULT, 1) };
  if (!UNARY[tag]) throw new OtsFormatError(`unknown op 0x${tag.toString(16)}`);
  return { tag };
}

const opKey = (op: Op) => `${op.tag}:${op.arg?.toString('hex') ?? ''}`;

function readTimestamp(r: Reader, msg: Buffer, depth: number): Timestamp {
  if (depth <= 0) throw new OtsFormatError('receipt nests too deep');
  const t: Timestamp = { msg, attestations: [], ops: [] };
  const take = (tag: number) => {
    if (tag === 0x00) t.attestations.push(readAttestation(r));
    else {
      const op = readOp(r, tag);
      if (t.ops.some((o) => opKey(o.op) === opKey(op))) throw new OtsFormatError('repeated op');
      t.ops.push({ op, stamp: readTimestamp(r, applyOp(op, msg), depth - 1) });
    }
  };
  let tag = r.byte();
  while (tag === 0xff) {
    take(r.byte());
    tag = r.byte();
  }
  take(tag);
  return t;
}

/** Parses a serialized timestamp (a calendar answer) committing to `msg`. */
export function parseTimestamp(bytes: Buffer, msg: Buffer): Timestamp {
  const r = new Reader(bytes);
  const t = readTimestamp(r, msg, MAX_DEPTH);
  if (!r.eof()) throw new OtsFormatError('trailing bytes after receipt');
  return t;
}

export function serializeTimestamp(t: Timestamp): Buffer {
  const parts: Buffer[] = [];
  const items: Array<() => Buffer> = [
    ...t.attestations.map((a) => () => Buffer.concat([Buffer.from([0x00]), writeAttestation(a)])),
    ...t.ops.map(
      ({ op, stamp }) =>
        () =>
          Buffer.concat([
            Buffer.from([op.tag]),
            op.arg ? varbytes(op.arg) : Buffer.alloc(0),
            serializeTimestamp(stamp),
          ]),
    ),
  ];
  if (items.length === 0) throw new OtsFormatError('empty timestamp');
  items.forEach((f, i) => {
    if (i < items.length - 1) parts.push(Buffer.from([0xff]));
    parts.push(f());
  });
  return Buffer.concat(parts);
}

/** A full `.ots` file for `ots verify -d <root> batch.ots`: header, sha256 file-hash op, the digest, the timestamp. */
export function otsFile(digest: Buffer, receipt: Buffer): Buffer {
  return Buffer.concat([OTS_FILE_MAGIC, Buffer.from([0x01, 0x08]), digest, receipt]);
}

function walk(t: Timestamp, f: (t: Timestamp) => void) {
  f(t);
  for (const o of t.ops) walk(o.stamp, f);
}

function merge(into: Timestamp, from: Timestamp) {
  if (!into.msg.equals(from.msg))
    throw new OtsFormatError('merged timestamps commit to different messages');
  for (const a of from.attestations)
    if (!into.attestations.some((b) => writeAttestation(b).equals(writeAttestation(a))))
      into.attestations.push(a);
  for (const o of from.ops) {
    const have = into.ops.find((x) => opKey(x.op) === opKey(o.op));
    if (have) merge(have.stamp, o.stamp);
    else into.ops.push(o);
  }
}

export function bitcoinHeights(t: Timestamp): number[] {
  const out: number[] = [];
  walk(t, (n) => {
    for (const a of n.attestations) if (a.kind === 'bitcoin') out.push(a.height);
  });
  return out.sort((a, b) => a - b);
}

export interface UpgradeResult {
  receipt: Buffer;
  changed: boolean;
  bitcoinHeights: number[];
  /** Calendars that answered "not yet" (HTTP 404: the commitment is not in Bitcoin yet). */
  notYet: string[];
  /** Calendars that could not be asked or gave no usable answer: unreachable, an HTTP error, a malformed
   * answer, or not https. This is about availability and says nothing about the receipt. */
  failed: Array<{ uri: string; reason: string }>;
}

/**
 * `ots upgrade`: asks each pending attestation's calendar for the rest of the path (GET <uri>/timestamp/<hex>)
 * and merges what comes back. Pending attestations stay, as in the reference client. Only https calendars are
 * asked, and answers are size-capped and parsed against the commitment they must start from.
 */
export async function upgradeReceipt(
  digest: Buffer,
  receipt: Buffer,
  fetchFn: typeof fetch = fetch,
): Promise<UpgradeResult> {
  const t = parseTimestamp(receipt, digest);
  const pending: Array<{ node: Timestamp; uri: string }> = [];
  walk(t, (n) => {
    for (const a of n.attestations) if (a.kind === 'pending') pending.push({ node: n, uri: a.uri });
  });
  const notYet: string[] = [];
  const failed: Array<{ uri: string; reason: string }> = [];
  let changed = false;
  for (const { node, uri } of pending) {
    if (!uri.startsWith('https://')) {
      failed.push({ uri, reason: 'NOT_HTTPS' });
      continue;
    }
    try {
      const res = await fetchFn(`${uri.replace(/\/$/, '')}/timestamp/${node.msg.toString('hex')}`, {
        headers: { accept: 'application/vnd.opentimestamps.v1' },
        signal: AbortSignal.timeout(20_000),
      });
      if (res.status === 404) {
        notYet.push(uri);
        continue;
      }
      if (!res.ok) {
        failed.push({ uri, reason: `HTTP_${res.status}` });
        continue;
      }
      const body = Buffer.from(await res.arrayBuffer());
      if (body.length > 64 * 1024) throw new OtsFormatError('calendar answer too large');
      const before = serializeTimestamp(node);
      merge(node, parseTimestamp(body, node.msg));
      if (!serializeTimestamp(node).equals(before)) changed = true;
    } catch (e) {
      failed.push({
        uri,
        reason: e instanceof OtsFormatError ? 'BAD_ANSWER' : 'UNREACHABLE',
      });
    }
  }
  return {
    receipt: serializeTimestamp(t),
    changed,
    bitcoinHeights: bitcoinHeights(t),
    notYet,
    failed,
  };
}
