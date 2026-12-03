/// <reference lib="webworker" />
// SHA-256 of a File/Blob off the main thread (spec §10.1: streaming, never whole-file in memory).
import { sha256Hex } from '@lawvault/lv-crypto-ts';

export type HashRequest = { blob: Blob };
export type HashMessage =
  | { type: 'progress'; bytes: number }
  | { type: 'done'; sha256: string }
  | { type: 'error'; message: string };

const post = (m: HashMessage) => (self as unknown as DedicatedWorkerGlobalScope).postMessage(m);

self.onmessage = async (e: MessageEvent<HashRequest>) => {
  try {
    let last = 0;
    const sha256 = await sha256Hex(e.data.blob.stream(), {
      onProgress: (bytes) => {
        // Throttle: one message per ~8 MiB keeps the main thread quiet on large files.
        if (bytes - last >= 8 * 1024 * 1024 || bytes === e.data.blob.size) {
          last = bytes;
          post({ type: 'progress', bytes });
        }
      },
    });
    post({ type: 'done', sha256 });
  } catch (err) {
    post({ type: 'error', message: err instanceof Error ? err.message : 'hashing failed' });
  }
};
