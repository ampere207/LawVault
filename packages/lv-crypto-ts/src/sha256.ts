import { createSHA256 } from 'hash-wasm';

/** Streaming chunk size used when hashing large byte arrays (spec §10.1: 64 KiB–4 MiB). */
export const HASH_CHUNK_BYTES = 4 * 1024 * 1024;

export type HashInput = Uint8Array | ReadableStream<Uint8Array> | AsyncIterable<Uint8Array>;

export interface HashOptions {
  /** Called with the number of bytes hashed so far. */
  onProgress?: (bytesHashed: number) => void;
  /** Aborts hashing (e.g. user cancelled an upload). */
  signal?: AbortSignal;
}

/**
 * SHA-256 of the given bytes as lowercase hex (the evidence fingerprint, spec §10.1).
 * Always streams: large inputs are fed in chunks and never copied whole.
 */
export async function sha256Hex(input: HashInput, opts: HashOptions = {}): Promise<string> {
  const hasher = await createSHA256();
  hasher.init();
  let total = 0;
  const feed = (chunk: Uint8Array) => {
    if (opts.signal?.aborted) throw opts.signal.reason ?? new DOMException('Aborted', 'AbortError');
    // Typed arrays from another realm (a worker, an iframe, jsdom vs Node) fail hash-wasm's type check.
    const view = chunk as ArrayBufferView;
    hasher.update(
      view instanceof Uint8Array
        ? view
        : new Uint8Array(view.buffer, view.byteOffset, view.byteLength),
    );
    total += chunk.byteLength;
    opts.onProgress?.(total);
  };

  if (input instanceof Uint8Array) {
    for (let off = 0; off < input.byteLength || off === 0; off += HASH_CHUNK_BYTES) {
      feed(input.subarray(off, Math.min(off + HASH_CHUNK_BYTES, input.byteLength)));
      if (input.byteLength === 0) break;
    }
  } else if (isReadableStream(input)) {
    const reader = input.getReader();
    try {
      for (;;) {
        const { done, value } = await reader.read();
        if (done) break;
        feed(value);
      }
    } finally {
      reader.releaseLock();
    }
  } else {
    for await (const chunk of input) feed(chunk);
  }
  return hasher.digest('hex');
}

function isReadableStream(x: unknown): x is ReadableStream<Uint8Array> {
  return typeof (x as ReadableStream | undefined)?.getReader === 'function';
}

/** Constant-shape comparison of two hex digests (case-insensitive). */
export function hashesEqual(a: string, b: string): boolean {
  const x = a.toLowerCase();
  const y = b.toLowerCase();
  if (x.length !== y.length) return false;
  let diff = 0;
  for (let i = 0; i < x.length; i++) diff |= x.charCodeAt(i) ^ y.charCodeAt(i);
  return diff === 0;
}
