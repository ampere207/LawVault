// RFC 3161 time-stamp client (spec §12.1, P2.1). Dependency-free: builds the TimeStampReq in DER and verifies the
// returned token fully — message imprint, nonce, CMS messageDigest attribute, the signer's ECDSA/RSA signature over the
// signed attributes, the timeStamping EKU and the chain to the configured TSA CA.
import { Injectable, Logger } from '@nestjs/common';
import { createHash, randomBytes, verify as verifySig, X509Certificate } from 'node:crypto';
import { readFileSync } from 'node:fs';
import { config } from '../../common/config';

const OID_SHA256 = '2.16.840.1.101.3.4.2.1';
const OID_SIGNED_DATA = '1.2.840.113549.1.7.2';
const OID_TST_INFO = '1.2.840.113549.1.9.16.1.4';
const OID_MESSAGE_DIGEST = '1.2.840.113549.1.9.4';
const EKU_TIME_STAMPING = '1.3.6.1.5.5.7.3.8';

// ---- minimal DER ---------------------------------------------------------------------------------------------------

interface Node {
  tag: number;
  /** Offset of the tag byte. */
  start: number;
  /** Offset of the first content byte. */
  body: number;
  end: number;
}

export class TsaError extends Error {
  override name = 'TsaError';
}

function node(buf: Buffer, at: number): Node {
  const tag = buf[at];
  let len = buf[at + 1];
  if (tag === undefined || len === undefined) throw new TsaError('truncated DER');
  let body = at + 2;
  if (len & 0x80) {
    const n = len & 0x7f;
    if (n === 0 || n > 4) throw new TsaError('unsupported DER length');
    len = 0;
    for (let i = 0; i < n; i++) len = len * 256 + (buf[body + i] ?? 0);
    body += n;
  }
  const end = body + len;
  if (end > buf.length) throw new TsaError('truncated DER');
  return { tag, start: at, body, end };
}

function children(buf: Buffer, n: Node): Node[] {
  const out: Node[] = [];
  for (let at = n.body; at < n.end;) {
    const c = node(buf, at);
    out.push(c);
    at = c.end;
  }
  return out;
}

function at(list: Node[], i: number, tag?: number): Node {
  const n = list[i];
  if (!n || (tag !== undefined && n.tag !== tag)) throw new TsaError('unexpected DER structure');
  return n;
}

const content = (buf: Buffer, n: Node) => buf.subarray(n.body, n.end);

function oid(buf: Buffer, n: Node): string {
  const b = content(buf, n);
  const first = b[0] ?? 0;
  const parts = [Math.floor(first / 40), first % 40];
  let v = 0;
  for (let i = 1; i < b.length; i++) {
    const x = b[i] ?? 0;
    v = v * 128 + (x & 0x7f);
    if (!(x & 0x80)) {
      parts.push(v);
      v = 0;
    }
  }
  return parts.join('.');
}

function enc(tag: number, body: Buffer): Buffer {
  const n = body.length;
  const len =
    n < 0x80
      ? Buffer.from([n])
      : n < 0x100
        ? Buffer.from([0x81, n])
        : Buffer.from([0x82, n >> 8, n & 0xff]);
  return Buffer.concat([Buffer.from([tag]), len, body]);
}

function encOid(dotted: string): Buffer {
  const [a = 0, b = 0, ...rest] = dotted.split('.').map(Number);
  const out = [a * 40 + b];
  for (const v of rest) {
    const bytes = [v & 0x7f];
    for (let x = Math.floor(v / 128); x > 0; x = Math.floor(x / 128))
      bytes.unshift((x & 0x7f) | 0x80);
    out.push(...bytes);
  }
  return enc(0x06, Buffer.from(out));
}

function encUInt(b: Buffer): Buffer {
  return enc(0x02, (b[0] ?? 0) & 0x80 ? Buffer.concat([Buffer.from([0]), b]) : b);
}

function genTime(buf: Buffer, n: Node): Date {
  // GeneralizedTime YYYYMMDDHHMMSS[.fff]Z
  const m = /^(\d{4})(\d{2})(\d{2})(\d{2})(\d{2})(\d{2})(\.\d+)?Z$/.exec(
    content(buf, n).toString('ascii'),
  );
  if (!m) throw new TsaError('bad genTime');
  return new Date(`${m[1]}-${m[2]}-${m[3]}T${m[4]}:${m[5]}:${m[6]}${(m[7] ?? '').slice(0, 4)}Z`);
}

// ---- request / verification ----------------------------------------------------------------------------------------

/** DER TimeStampReq for a SHA-256 digest, asking for the signer certificate. */
export function buildRequest(sha256Hex: string, nonce: Buffer): Buffer {
  const alg = enc(0x30, Buffer.concat([encOid(OID_SHA256), Buffer.from([0x05, 0x00])]));
  const imprint = enc(0x30, Buffer.concat([alg, enc(0x04, Buffer.from(sha256Hex, 'hex'))]));
  return enc(
    0x30,
    Buffer.concat([
      Buffer.from([0x02, 0x01, 0x01]),
      imprint,
      encUInt(nonce),
      Buffer.from([0x01, 0x01, 0xff]),
    ]),
  );
}

export interface VerifiedToken {
  genTime: Date;
  /** Subject of the TSA signing certificate. */
  tsaName: string;
  nonce: Buffer | null;
}

/**
 * Verifies a TimeStampToken (CMS ContentInfo, DER) for `sha256Hex` against the CA in `caPem`. Throws TsaError on any
 * failure, so a returned value means the token is valid.
 */
export function verifyToken(token: Buffer, sha256Hex: string, caPem: string): VerifiedToken {
  const ci = children(token, node(token, 0));
  if (oid(token, at(ci, 0, 0x06)) !== OID_SIGNED_DATA)
    throw new TsaError('token is not CMS SignedData');
  const sd = children(token, at(children(token, at(ci, 1, 0xa0)), 0, 0x30));
  const encap = children(token, at(sd, 2, 0x30));
  if (oid(token, at(encap, 0, 0x06)) !== OID_TST_INFO)
    throw new TsaError('token does not carry TSTInfo');
  const tstOctets = at(children(token, at(encap, 1, 0xa0)), 0, 0x04);
  const tstDer = content(token, tstOctets);

  // TSTInfo
  const tst = children(tstDer, node(tstDer, 0));
  const imprint = children(tstDer, at(tst, 2, 0x30));
  if (oid(tstDer, at(children(tstDer, at(imprint, 0, 0x30)), 0, 0x06)) !== OID_SHA256)
    throw new TsaError('token is not over SHA-256');
  if (content(tstDer, at(imprint, 1, 0x04)).toString('hex') !== sha256Hex.toLowerCase())
    throw new TsaError('token is for a different hash');
  const time = genTime(tstDer, at(tst, 4, 0x18));
  const nonceNode = tst.slice(5).find((n) => n.tag === 0x02);
  const nonce = nonceNode ? content(tstDer, nonceNode) : null;

  // Signer certificate and signer info
  const certSet = sd.find((n) => n.tag === 0xa0);
  if (!certSet) throw new TsaError('token carries no certificate');
  const certNode = at(children(token, certSet), 0, 0x30);
  const cert = new X509Certificate(token.subarray(certNode.start, certNode.end));
  const signerInfos = sd[sd.length - 1];
  if (!signerInfos || signerInfos.tag !== 0x31) throw new TsaError('token has no signer');
  const si = children(token, at(children(token, signerInfos), 0, 0x30));
  const attrs = si.find((n) => n.tag === 0xa0);
  const sig = si.find((n, i) => n.tag === 0x04 && i > 3);
  if (!attrs || !sig) throw new TsaError('signer info lacks signed attributes');

  let digestOk = false;
  for (const a of children(token, attrs)) {
    const parts = children(token, a);
    if (oid(token, at(parts, 0, 0x06)) !== OID_MESSAGE_DIGEST) continue;
    const want = content(token, at(children(token, at(parts, 1, 0x31)), 0, 0x04));
    digestOk = want.equals(createHash('sha256').update(tstDer).digest());
  }
  if (!digestOk) throw new TsaError('messageDigest does not match TSTInfo');

  // The signature covers the DER of the signed attributes as a SET (tag 0x31), not the [0] implicit tag.
  const signed = Buffer.from(token.subarray(attrs.start, attrs.end));
  signed[0] = 0x31;
  if (!verifySig('sha256', signed, cert.publicKey, content(token, sig)))
    throw new TsaError('TSA signature is invalid');

  const ca = new X509Certificate(caPem);
  if (!cert.checkIssued(ca) || !cert.verify(ca.publicKey))
    throw new TsaError('TSA certificate does not chain to the configured CA');
  if (Date.parse(cert.validTo) < time.getTime() || Date.parse(cert.validFrom) > time.getTime())
    throw new TsaError('TSA certificate was not valid at genTime');
  if (!(cert.keyUsage ?? []).includes(EKU_TIME_STAMPING))
    throw new TsaError('certificate is not for time stamping');
  return { genTime: time, tsaName: cert.subject.replaceAll('\n', ', '), nonce };
}

/** Extracts the TimeStampToken from a TimeStampResp, refusing anything but granted (0) or grantedWithMods (1). */
export function tokenFromResponse(resp: Buffer): Buffer {
  const top = children(resp, node(resp, 0));
  const status = content(resp, at(children(resp, at(top, 0, 0x30)), 0, 0x02));
  const code = status.length === 1 ? (status[0] ?? 99) : 99;
  if (code > 1) throw new TsaError(`TSA refused the request (status ${code})`);
  const tok = at(top, 1, 0x30);
  return Buffer.from(resp.subarray(tok.start, tok.end));
}

// ---- port -----------------------------------------------------------------------------------------------------------

export interface TsaStamp {
  tsaName: string;
  tokenDer: Buffer;
  tokenSha256: string;
  genTime: Date;
  hashAlgo: 'SHA-256';
  verified: boolean;
}

export abstract class TsaPort {
  /** A verified timestamp over the digest, or null when no TSA is configured. Throws TsaError when the TSA fails. */
  abstract stamp(sha256Hex: string): Promise<TsaStamp | null>;
  /** Re-verifies a stored token. */
  abstract check(tokenDer: Buffer, sha256Hex: string): VerifiedToken;
}

@Injectable()
export class Rfc3161Tsa extends TsaPort {
  private readonly log = new Logger('Tsa');
  private ca: string | null = null;

  private caPem(): string {
    const path = config().TSA_CA_CERT_PATH;
    if (!path) throw new TsaError('TSA_CA_CERT_PATH is not set');
    this.ca ??= readFileSync(path, 'utf8');
    return this.ca;
  }

  async stamp(sha256Hex: string): Promise<TsaStamp | null> {
    const url = config().TSA_URL;
    if (!url) return null;
    const nonce = randomBytes(8);
    nonce[0] = ((nonce[0] ?? 0) & 0x7f) | 0x01; // positive and minimal, so it round-trips byte for byte
    let res: Response;
    try {
      res = await fetch(url, {
        method: 'POST',
        headers: { 'content-type': 'application/timestamp-query' },
        body: new Uint8Array(buildRequest(sha256Hex, nonce)),
        signal: AbortSignal.timeout(10_000),
      });
    } catch (e) {
      throw new TsaError(`TSA unreachable: ${(e as Error).message}`);
    }
    if (!res.ok) throw new TsaError(`TSA answered HTTP ${res.status}`);
    const token = tokenFromResponse(Buffer.from(await res.arrayBuffer()));
    const v = this.check(token, sha256Hex);
    if (!v.nonce?.equals(nonce)) throw new TsaError('TSA nonce does not match the request');
    this.log.debug(`stamped ${sha256Hex.slice(0, 12)}… at ${v.genTime.toISOString()}`);
    return {
      tsaName: v.tsaName,
      tokenDer: token,
      tokenSha256: createHash('sha256').update(token).digest('hex'),
      genTime: v.genTime,
      hashAlgo: 'SHA-256',
      verified: true,
    };
  }

  check(tokenDer: Buffer, sha256Hex: string): VerifiedToken {
    return verifyToken(tokenDer, sha256Hex, this.caPem());
  }
}
