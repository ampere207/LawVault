import { Injectable } from '@nestjs/common';
import { connect, type Socket } from 'node:net';
import { config } from '../../common/config';

/**
 * Malware scan of evidence bytes (open work plan step 6). The result is an observed fact about the item: the
 * engine, its signature version and what it reported. A scanner that is not configured, unreachable or refuses the
 * file gives NOT_SCANNED with a reason, never CLEAN. The bytes are only read; nothing is changed or removed.
 */
export type ScanOutcome =
  | { result: 'CLEAN'; engine: string }
  | { result: 'DETECTED'; engine: string; signature: string }
  | { result: 'NOT_SCANNED'; engine: string | null; reason: string };

export abstract class ScanPort {
  abstract scan(bytes: () => AsyncIterable<Uint8Array>): Promise<ScanOutcome>;
}

const CHUNK = 64 * 1024;
const REPLY_MAX = 4096;

/** One clamd command over TCP; resolves with the NUL-terminated reply (z-prefixed commands). */
function talk(
  host: string,
  port: number,
  timeoutMs: number,
  send: (s: Socket) => Promise<void>,
): Promise<string> {
  return new Promise((resolve, reject) => {
    const s = connect({ host, port });
    let reply = '';
    let done = false;
    const finish = (err: Error | null) => {
      if (done) return;
      done = true;
      s.destroy();
      if (err) reject(err);
      else resolve(reply.replace(/\0+$/, '').trim());
    };
    s.setTimeout(timeoutMs, () => finish(new Error('TIMEOUT')));
    s.on('error', (e) => finish(e));
    s.on('data', (d) => {
      reply += d.toString('utf8');
      if (reply.length > REPLY_MAX) finish(new Error('REPLY_TOO_LONG'));
      else if (reply.includes('\0')) finish(null);
    });
    s.on('end', () => finish(null));
    s.on('connect', () => {
      send(s).catch((e: unknown) => finish(e as Error));
    });
  });
}

const write = (s: Socket, b: Uint8Array) =>
  new Promise<void>((res, rej) => s.write(b, (e) => (e ? rej(e) : res())));

/** Parses clamd's INSTREAM reply: "stream: OK", "stream: <Signature> FOUND" or "... ERROR". */
export function parseReply(reply: string, engine: string): ScanOutcome {
  const r = reply.replace(/^stream:\s*/, '');
  if (r === 'OK') return { result: 'CLEAN', engine };
  const found = /^(.+) FOUND$/.exec(r);
  if (found?.[1]) return { result: 'DETECTED', engine, signature: found[1].slice(0, 200) };
  if (/size limit exceeded/i.test(r)) return { result: 'NOT_SCANNED', engine, reason: 'TOO_LARGE' };
  return { result: 'NOT_SCANNED', engine, reason: 'SCANNER_ERROR' };
}

@Injectable()
export class ClamdScanner extends ScanPort {
  async scan(bytes: () => AsyncIterable<Uint8Array>): Promise<ScanOutcome> {
    const { CLAMD_HOST: host, CLAMD_PORT: port, CLAMD_TIMEOUT_SEC: t } = config();
    if (!host) return { result: 'NOT_SCANNED', engine: null, reason: 'NOT_CONFIGURED' };
    let engine: string;
    try {
      // "ClamAV 1.4.3/27850/Fri Dec 12 09:21:34 2026": engine version / signature database version / date.
      engine = (await talk(host, port, 10_000, (s) => write(s, Buffer.from('zVERSION\0')))).slice(
        0,
        120,
      );
    } catch {
      return { result: 'NOT_SCANNED', engine: null, reason: 'UNREACHABLE' };
    }
    try {
      const reply = await talk(host, port, t * 1000, async (s) => {
        await write(s, Buffer.from('zINSTREAM\0'));
        for await (const chunk of bytes()) {
          for (let i = 0; i < chunk.length; i += CHUNK) {
            const part = chunk.subarray(i, i + CHUNK);
            const len = Buffer.alloc(4);
            len.writeUInt32BE(part.length);
            await write(s, len);
            await write(s, part);
          }
        }
        await write(s, Buffer.alloc(4));
      });
      return parseReply(reply, engine);
    } catch (e) {
      // clamd closes the connection once a stream passes its size limit; the reply may be lost with it.
      const reason = (e as Error).message === 'TIMEOUT' ? 'TIMEOUT' : 'UNREACHABLE';
      return { result: 'NOT_SCANNED', engine, reason };
    }
  }
}
