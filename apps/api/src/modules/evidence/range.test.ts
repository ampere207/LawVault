import { describe, expect, it } from 'vitest';
import { parseRange, sliceStream } from './range';

const ETAG = '"abc"';

describe('parseRange', () => {
  it('ignores absent, multi, other-unit and malformed ranges (whole file)', () => {
    for (const h of [
      undefined,
      '',
      'bytes=0-1,4-5',
      'items=0-1',
      'bytes=a-b',
      'bytes=-',
      'bytes=5-2',
    ])
      expect(parseRange(h, 100, ETAG)).toBeNull();
  });

  it('reads first-last, open-ended and suffix ranges, clamped to the size', () => {
    expect(parseRange('bytes=0-9', 100, ETAG)).toEqual({ start: 0, end: 9 });
    expect(parseRange('bytes=90-', 100, ETAG)).toEqual({ start: 90, end: 99 });
    expect(parseRange('bytes=90-500', 100, ETAG)).toEqual({ start: 90, end: 99 });
    expect(parseRange('bytes=-10', 100, ETAG)).toEqual({ start: 90, end: 99 });
    expect(parseRange('bytes=-500', 100, ETAG)).toEqual({ start: 0, end: 99 });
  });

  it('refuses a start past the end and an empty suffix', () => {
    expect(parseRange('bytes=100-', 100, ETAG)).toBe('unsatisfiable');
    expect(parseRange('bytes=-0', 100, ETAG)).toBe('unsatisfiable');
    expect(parseRange('bytes=0-', 0, ETAG)).toBe('unsatisfiable');
  });

  it('honours If-Range only for the current ETag', () => {
    expect(parseRange('bytes=0-9', 100, ETAG, ETAG)).toEqual({ start: 0, end: 9 });
    expect(parseRange('bytes=0-9', 100, ETAG, '"old"')).toBeNull();
    expect(parseRange('bytes=0-9', 100, ETAG, 'Wed, 21 Oct 2026 07:28:00 GMT')).toBeNull();
  });
});

describe('sliceStream', () => {
  const bytes = Buffer.from(Array.from({ length: 50 }, (_, i) => i));
  const chunks = [bytes.subarray(0, 7), bytes.subarray(7, 20), bytes.subarray(20, 50)];

  async function collect(start: number, end: number) {
    let cleaned = false;
    let read = 0;
    const source = (async function* () {
      try {
        for (const c of chunks) {
          read++;
          yield c;
        }
      } finally {
        cleaned = true;
      }
    })();
    const out: Buffer[] = [];
    for await (const c of sliceStream(source, { start, end })) out.push(c);
    return { got: Buffer.concat(out), cleaned, read };
  }

  it('returns exactly the bytes asked for across chunk borders', async () => {
    for (const [s, e] of [
      [0, 49],
      [0, 0],
      [5, 9],
      [6, 7],
      [7, 19],
      [19, 20],
      [49, 49],
    ] as const) {
      const { got } = await collect(s, e);
      expect(got.equals(bytes.subarray(s, e + 1))).toBe(true);
    }
  });

  it('stops reading after the range and still lets the source clean up', async () => {
    const r = await collect(2, 5);
    expect(r.read).toBe(1);
    expect(r.cleaned).toBe(true);
  });
});
