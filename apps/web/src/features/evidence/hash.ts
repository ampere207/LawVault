import { sha256Hex } from '@lawvault/lv-crypto-ts';
import type { HashMessage } from './hash.worker';

export interface HashOptions {
  onProgress?: (bytes: number) => void;
  signal?: AbortSignal;
}

/**
 * SHA-256 (lowercase hex) of a file or blob, computed in a Web Worker so large evidence never blocks the UI.
 * Falls back to the main thread where workers are unavailable (unit tests).
 */
export function hashBlob(blob: Blob, opts: HashOptions = {}): Promise<string> {
  if (typeof Worker === 'undefined') {
    const o = { onProgress: opts.onProgress, signal: opts.signal };
    // Some environments (jsdom) lack Blob.stream(); small test blobs can be read whole.
    return typeof blob.stream === 'function'
      ? sha256Hex(blob.stream(), o)
      : blob.arrayBuffer().then((b) => sha256Hex(new Uint8Array(b), o));
  }

  return new Promise((resolve, reject) => {
    const worker = new Worker(new URL('./hash.worker.ts', import.meta.url), { type: 'module' });
    const stop = () => worker.terminate();
    const onAbort = () => {
      stop();
      reject(opts.signal?.reason ?? new DOMException('Aborted', 'AbortError'));
    };
    if (opts.signal?.aborted) return onAbort();
    opts.signal?.addEventListener('abort', onAbort, { once: true });
    worker.onmessage = (e: MessageEvent<HashMessage>) => {
      const m = e.data;
      if (m.type === 'progress') opts.onProgress?.(m.bytes);
      else {
        opts.signal?.removeEventListener('abort', onAbort);
        stop();
        if (m.type === 'done') resolve(m.sha256);
        else reject(new Error(m.message));
      }
    };
    worker.onerror = (e) => {
      opts.signal?.removeEventListener('abort', onAbort);
      stop();
      reject(new Error(e.message || 'hashing failed'));
    };
    worker.postMessage({ blob });
  });
}
