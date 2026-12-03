import {
  ApiError,
  createUpload,
  getUpload,
  type CreateUploadRequest,
  type UploadSession,
} from '@lawvault/api-client-ts';
import * as tus from 'tus-js-client';
import { refreshSession, useSession } from '@/features/auth/session';
import { hashBlob } from './hash';

/**
 * One web upload, end to end (spec §11.5, §10.4):
 *   hash in the browser (worker) → declare name/type/size/SHA-256 → send bytes with tus (resumable)
 *   → wait while the server re-hashes, encrypts, stores on IPFS + S3 and reads both back → evidence id.
 * The server rejects the file if its bytes do not match the declared fingerprint.
 */
export type UploadPhase = 'hashing' | 'declaring' | 'sending' | 'sealing' | 'done' | 'failed';

export interface UploadProgress {
  phase: UploadPhase;
  /** 0..1 within the current phase (hashing, sending). */
  fraction: number;
  sha256?: string;
  uploadId?: string;
  evidenceId?: string;
  /** Stable code from the API or the client (e.g. HASH_MISMATCH, OFFLINE). */
  failureCode?: string;
}

export interface TusLike {
  start(): void;
  abort(): Promise<void> | void;
}

export interface UploadDeps {
  hash: typeof hashBlob;
  declare: (
    caseId: string,
    body: CreateUploadRequest,
    idempotencyKey: string,
  ) => Promise<UploadSession>;
  send: (
    file: Blob,
    session: UploadSession,
    cb: {
      onProgress: (sent: number, total: number) => void;
      onSuccess: () => void;
      onError: (e: Error) => void;
    },
  ) => TusLike;
  status: (uploadId: string) => Promise<UploadSession>;
  sleep: (ms: number) => Promise<void>;
}

const CHUNK = 8 * 1024 * 1024;

export const liveDeps: UploadDeps = {
  hash: hashBlob,
  declare: (caseId, body, key) =>
    createUpload(caseId, body, { headers: { 'Idempotency-Key': key } }),
  send: (file, session, cb) =>
    new tus.Upload(file, {
      uploadUrl: session.uploadUrl,
      chunkSize: CHUNK,
      retryDelays: [0, 1000, 3000, 5000, 10000],
      // The access token lives in memory only and is read fresh for every request.
      onBeforeRequest: (req) => {
        const token = useSession.getState().accessToken;
        if (token) req.setHeader('Authorization', `Bearer ${token}`);
      },
      onShouldRetry: (err) => {
        const status = err.originalResponse?.getStatus() ?? 0;
        if (status === 401) {
          void refreshSession();
          return true;
        }
        return status === 0 || status === 423 || status >= 500;
      },
      onProgress: cb.onProgress,
      onSuccess: cb.onSuccess,
      onError: cb.onError,
    }),
  status: (id) => getUpload(id),
  sleep: (ms) => new Promise((r) => setTimeout(r, ms)),
};

export function codeOf(e: unknown): string {
  if (e instanceof ApiError) return e.code;
  if (e instanceof DOMException && e.name === 'AbortError') return 'CANCELLED';
  if (e instanceof TypeError) return 'OFFLINE';
  const status = (
    e as { originalResponse?: { getStatus(): number } } | null
  )?.originalResponse?.getStatus();
  if (status === 0 || status === undefined) return 'UPLOAD_INTERRUPTED';
  return `HTTP_${status}`;
}

export async function runUpload(
  caseId: string,
  file: File,
  meta: Pick<CreateUploadRequest, 'title' | 'sensitivity'>,
  onUpdate: (p: UploadProgress) => void,
  deps: UploadDeps = liveDeps,
  signal?: AbortSignal,
): Promise<UploadProgress> {
  let state: UploadProgress = { phase: 'hashing', fraction: 0 };
  const set = (patch: Partial<UploadProgress>) => {
    state = { ...state, ...patch };
    onUpdate(state);
  };
  set({});
  try {
    const sha256 = await deps.hash(file, {
      signal,
      onProgress: (b) => set({ fraction: file.size ? b / file.size : 1 }),
    });
    set({ phase: 'declaring', fraction: 0, sha256 });
    const session = await deps.declare(
      caseId,
      {
        filename: file.name,
        mimeType: file.type || 'application/octet-stream',
        sizeBytes: file.size,
        sha256,
        ...meta,
      },
      crypto.randomUUID(),
    );
    set({ phase: 'sending', uploadId: session.id });

    if (session.state === 'RECEIVING' && file.size > 0) {
      await new Promise<void>((resolve, reject) => {
        const upload = deps.send(file, session, {
          onProgress: (sent, total) => set({ fraction: total ? sent / total : 1 }),
          onSuccess: resolve,
          onError: reject,
        });
        signal?.addEventListener(
          'abort',
          () => {
            void upload.abort();
            reject(new DOMException('Aborted', 'AbortError'));
          },
          { once: true },
        );
        upload.start();
      });
    }

    set({ phase: 'sealing', fraction: 1 });
    for (let delay = 400; ; delay = Math.min(delay * 1.5, 3000)) {
      const s = await deps.status(session.id);
      if (s.state === 'DONE' && s.evidenceId)
        return (set({ phase: 'done', evidenceId: s.evidenceId }), state);
      if (s.state === 'FAILED')
        return (set({ phase: 'failed', failureCode: s.failureCode ?? 'FAILED' }), state);
      await deps.sleep(delay);
    }
  } catch (e) {
    set({ phase: 'failed', failureCode: codeOf(e) });
    return state;
  }
}

/** Plain-language explanations for failure codes (no jargon, says what to do). */
export const UPLOAD_FAILURE: Record<string, string> = {
  HASH_MISMATCH:
    'The file changed between fingerprinting and upload, or arrived damaged. Nothing was stored. Try again.',
  SIZE_MISMATCH:
    'The file arrived with a different size than declared. Nothing was stored. Try again.',
  STORAGE_UNAVAILABLE:
    'Secure storage is unavailable right now. Nothing was stored. Try again shortly.',
  READBACK_FAILED:
    'Stored copies could not be verified after writing, so the upload was not recorded. Report this to your administrator.',
  FORBIDDEN: 'You no longer have permission to add evidence to this case.',
  CASE_CLOSED: 'This case is closed, so evidence cannot be added.',
  UPLOAD_TOO_LARGE: 'This file is larger than the upload limit.',
  EXPIRED: 'The upload took too long and expired. Start it again.',
  OFFLINE: 'You’re offline. Reconnect and try again.',
  UPLOAD_INTERRUPTED:
    'The connection dropped during the upload. Try again; it resumes where it stopped.',
  CANCELLED: 'Upload cancelled.',
};
