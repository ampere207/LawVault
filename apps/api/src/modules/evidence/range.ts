/**
 * HTTP byte ranges for evidence content (RFC 9110 §14). Only a single range is honoured; anything else that is
 * not understood (several ranges, another unit, bad syntax) is ignored and the whole file is sent, which the RFC
 * allows. A range that starts past the end is refused with 416.
 */
export type ByteRange = { start: number; end: number };

export type RangeAsk = ByteRange | 'unsatisfiable' | null;

const SINGLE = /^bytes=(\d*)-(\d*)$/;

/**
 * `null`: send the whole file. `'unsatisfiable'`: answer 416. Otherwise the inclusive range to send.
 * `ifRange` is the request's If-Range; the range is used only when it names the current ETag (or is absent).
 */
export function parseRange(
  header: string | undefined,
  size: number,
  etag: string,
  ifRange?: string,
): RangeAsk {
  if (!header) return null;
  if (ifRange !== undefined && ifRange.trim() !== etag) return null;
  const m = SINGLE.exec(header.trim());
  if (!m) return null;
  const [, a, b] = m;
  if (a === '' && b === '') return null;
  if (a === '') {
    // Suffix: the last n bytes.
    const n = Number(b);
    if (n === 0) return 'unsatisfiable';
    if (size === 0) return 'unsatisfiable';
    return { start: Math.max(0, size - n), end: size - 1 };
  }
  const start = Number(a);
  if (!Number.isSafeInteger(start)) return null;
  if (start >= size) return 'unsatisfiable';
  const end = b === '' ? size - 1 : Number(b);
  if (!Number.isSafeInteger(end) || end < start) return null;
  return { start, end: Math.min(end, size - 1) };
}

/**
 * Passes on only bytes [start, end] of a stream and stops reading once past `end`. Leaving a `for await` early
 * calls the source's `return()`, so a source that cleans up in `finally` (the decrypting stream zeroises its key)
 * still does so.
 */
export async function* sliceStream(
  source: AsyncIterable<Buffer>,
  { start, end }: ByteRange,
): AsyncGenerator<Buffer> {
  let pos = 0;
  for await (const chunk of source) {
    const from = Math.max(start - pos, 0);
    const to = Math.min(end + 1 - pos, chunk.length);
    pos += chunk.length;
    if (to > from) yield chunk.subarray(from, to);
    if (pos > end) break;
  }
}
