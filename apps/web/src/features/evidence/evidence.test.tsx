import { ApiError, type EvidenceDetail, type UploadSession } from '@lawvault/api-client-ts';
import { sha256Hex } from '@lawvault/lv-crypto-ts';
import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import { render, screen } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';
import { installApiAuth, useSession } from '@/features/auth/session';
import { AUTH_USER } from '@/test-utils/api';
import { EvidenceViewer, readWatermark } from './EvidenceViewer';
import { runUpload, type UploadDeps, type UploadProgress } from './upload';

const CASE_ID = '0193a1b2-0000-7000-8000-00000000c001';

function session(p: Partial<UploadSession> = {}): UploadSession {
  return {
    id: 'up-1',
    caseId: CASE_ID,
    uploadUrl: '/api/v1/uploads/tus/up-1',
    state: 'RECEIVING',
    offset: 0,
    sizeBytes: 5,
    evidenceId: null,
    failureCode: null,
    expiresAt: '2026-12-05T00:00:00Z',
    ...p,
  };
}

function fakeDeps(over: Partial<UploadDeps> = {}) {
  const sent: Blob[] = [];
  const declared: unknown[] = [];
  const statuses = [
    session({ state: 'FINALIZING' }),
    session({ state: 'DONE', evidenceId: 'ev-1' }),
  ];
  const deps: UploadDeps = {
    hash: (blob, opts) => {
      opts?.onProgress?.(blob.size);
      return sha256Hex(new Uint8Array(5));
    },
    declare: (_c, body) => (
      declared.push(body),
      Promise.resolve(session({ sizeBytes: body.sizeBytes }))
    ),
    send: (file, _s, cb) => ({
      start: () => {
        sent.push(file);
        cb.onProgress(file.size, file.size);
        cb.onSuccess();
      },
      abort: () => undefined,
    }),
    status: () =>
      Promise.resolve(statuses.shift() ?? session({ state: 'DONE', evidenceId: 'ev-1' })),
    sleep: () => Promise.resolve(),
    ...over,
  };
  return { deps, sent, declared };
}

describe('runUpload', () => {
  it('hashes, declares the fingerprint, sends with tus, then waits for the server to seal it', async () => {
    const { deps, sent, declared } = fakeDeps();
    const phases: UploadProgress['phase'][] = [];
    const file = new File([new Uint8Array(5)], 'still.jpg', { type: 'image/jpeg' });
    const final = await runUpload(
      CASE_ID,
      file,
      { title: 'still.jpg', sensitivity: 'NORMAL' },
      (p) => {
        if (phases.at(-1) !== p.phase) phases.push(p.phase);
      },
      deps,
    );
    expect(final).toMatchObject({ phase: 'done', evidenceId: 'ev-1' });
    expect(phases).toEqual(['hashing', 'declaring', 'sending', 'sealing', 'done']);
    expect(declared[0]).toMatchObject({
      filename: 'still.jpg',
      mimeType: 'image/jpeg',
      sizeBytes: 5,
      sha256: await sha256Hex(new Uint8Array(5)),
    });
    expect(sent).toHaveLength(1);
  });

  it('reports the server’s refusal (e.g. the bytes did not match the declared hash)', async () => {
    const { deps } = fakeDeps({
      status: () => Promise.resolve(session({ state: 'FAILED', failureCode: 'HASH_MISMATCH' })),
    });
    const final = await runUpload(CASE_ID, new File(['hello'], 'a.txt'), {}, () => undefined, deps);
    expect(final).toMatchObject({ phase: 'failed', failureCode: 'HASH_MISMATCH' });
  });

  it('surfaces API refusals at declaration and sends nothing', async () => {
    const { deps, sent } = fakeDeps({
      declare: () =>
        Promise.reject(new ApiError({ type: 'x', title: 'x', status: 409, code: 'CASE_CLOSED' })),
    });
    const final = await runUpload(CASE_ID, new File(['hello'], 'a.txt'), {}, () => undefined, deps);
    expect(final).toMatchObject({ phase: 'failed', failureCode: 'CASE_CLOSED' });
    expect(sent).toHaveLength(0);
  });

  it('skips sending for an empty file (complete when declared)', async () => {
    const { deps, sent } = fakeDeps({
      declare: () => Promise.resolve(session({ state: 'FINALIZING', sizeBytes: 0 })),
    });
    const final = await runUpload(CASE_ID, new File([], 'empty.txt'), {}, () => undefined, deps);
    expect(final.phase).toBe('done');
    expect(sent).toHaveLength(0);
  });

  it('can be cancelled while sending', async () => {
    const ctrl = new AbortController();
    const { deps } = fakeDeps({
      send: () => ({ start: () => ctrl.abort(), abort: () => undefined }),
    });
    const final = await runUpload(
      CASE_ID,
      new File(['hello'], 'a.txt'),
      {},
      () => undefined,
      deps,
      ctrl.signal,
    );
    expect(final).toMatchObject({ phase: 'failed', failureCode: 'CANCELLED' });
  });
});

const bytesOf = (s: string) => Uint8Array.from(Array.from(s, (ch) => ch.charCodeAt(0)));
const BYTES = bytesOf('witness statement, page 1');

async function evidence(p: Partial<EvidenceDetail> = {}): Promise<EvidenceDetail> {
  return {
    id: '0193a1b2-0000-7000-8000-00000000e001',
    code: 'LV-EV-2026-000001',
    caseId: CASE_ID,
    title: 'Statement',
    mediaType: 'DOCUMENT',
    mimeType: 'text/plain',
    sizeBytes: BYTES.length,
    sha256: await sha256Hex(BYTES),
    originalFilename: 'statement.txt',
    sensitivity: 'NORMAL',
    status: 'RECEIVED',
    integrity: 'VERIFIED',
    lastVerifiedAt: '2026-12-04T10:00:00Z',
    source: 'WEB_UPLOAD',
    onLedger: false,
    holderOrg: 'POLICE',
    uploadedBy: { id: 'u1', name: 'Meera Iyer', username: 'meera.investigator', org: 'POLICE' },
    createdAt: '2026-12-04T10:00:00Z',
    description: null,
    caseCode: 'LV-CASE-2026-0001',
    caseStatus: 'OPEN',
    metadata: {
      capturedAt: null,
      receivedAt: { value: '2026-12-04T10:00:00Z', source: 'SERVER', uncertaintySec: null },
      location: null,
      missingFields: ['capturedAt', 'location'],
      userNotes: null,
      contentType: { detected: 'image/jpeg', agrees: true },
    },
    storage: [],
    recentChecks: [],
    malwareScan: null,
    can: { viewContent: true, verify: true, reviewMalware: false },
    ...p,
  };
}

function wrap(ui: React.ReactNode) {
  const client = new QueryClient({ defaultOptions: { queries: { retry: false } } });
  render(<QueryClientProvider client={client}>{ui}</QueryClientProvider>);
  return userEvent.setup();
}

describe('EvidenceViewer', () => {
  beforeEach(() => {
    installApiAuth();
    useSession.setState({ status: 'signedIn', accessToken: 'access-1', user: AUTH_USER });
    vi.stubGlobal(
      'URL',
      Object.assign(URL, { createObjectURL: () => 'blob:x', revokeObjectURL: () => undefined }),
    );
  });
  afterEach(() => vi.unstubAllGlobals());

  const serve = (bytes: Uint8Array, sha: string, extra: Record<string, string> = {}) =>
    vi.stubGlobal(
      'fetch',
      vi.fn(
        async () =>
          new Response(bytes as unknown as BodyInit, {
            status: 200,
            headers: { 'x-evidence-sha256': sha, 'x-served-from': 'IPFS', ...extra },
          }),
      ),
    );

  it('marks a sealed preview with the server’s viewer watermark', async () => {
    const e = await evidence({ sensitivity: 'SEALED', mediaType: 'IMAGE', mimeType: 'image/png' });
    const mark = 'Meera Iyer (meera.investigator) · 2026-12-12 09:30 UTC · ref req-1';
    serve(BYTES, e.sha256, { 'x-lv-watermark': encodeURIComponent(mark) });
    const user = wrap(<EvidenceViewer evidence={e} />);
    await user.click(screen.getByRole('button', { name: /View and verify/ }));
    expect(await screen.findByText(/Sealed item: the preview is marked/)).toHaveTextContent(mark);
    const overlay = screen.getByTestId('watermark');
    expect(overlay).toHaveAttribute('aria-hidden');
    expect(overlay.textContent).toContain(mark);
    expect(screen.getByRole('img', { name: 'Statement' })).toBeInTheDocument();
  });

  it('draws no watermark without the header, and none from an undecodable one', async () => {
    expect(readWatermark(null)).toBeNull();
    expect(readWatermark('%E0%A4%A')).toBeNull();
    expect(readWatermark(encodeURIComponent('ಮೀರಾ · ref 1'))).toBe('ಮೀರಾ · ref 1');
    const e = await evidence({ mediaType: 'IMAGE', mimeType: 'image/png' });
    serve(BYTES, e.sha256);
    const user = wrap(<EvidenceViewer evidence={e} />);
    await user.click(screen.getByRole('button', { name: /View and verify/ }));
    await screen.findByRole('img', { name: 'Statement' });
    expect(screen.queryByTestId('watermark')).not.toBeInTheDocument();
  });

  it('re-hashes the received bytes in the browser and shows the Verified seal when they match', async () => {
    const e = await evidence();
    serve(BYTES, e.sha256);
    const user = wrap(<EvidenceViewer evidence={e} />);
    await user.click(screen.getByRole('button', { name: /View and verify/ }));
    expect(
      await screen.findByText(/Re-hashed on this computer: matches the registered SHA-256/),
    ).toBeInTheDocument();
    expect(screen.getByRole('img', { name: /Integrity: Verified/ })).toBeInTheDocument();
    const fetchMock = vi.mocked(fetch);
    const headers = new Headers(fetchMock.mock.calls[0]?.[1]?.headers);
    expect(headers.get('authorization')).toBe('Bearer access-1');
  });

  it('refuses to show bytes that do not match the fingerprint', async () => {
    const e = await evidence();
    serve(bytesOf('tampered statement page 1'), e.sha256);
    const user = wrap(<EvidenceViewer evidence={e} />);
    await user.click(screen.getByRole('button', { name: /View and verify/ }));
    expect(await screen.findByRole('alert')).toHaveTextContent(
      /do not match the registered fingerprint/,
    );
    expect(screen.getByRole('img', { name: /Integrity: Hash mismatch/ })).toBeInTheDocument();
  });

  it('explains blocked content instead of offering to open it', async () => {
    wrap(
      <EvidenceViewer
        evidence={await evidence({
          integrity: 'MISMATCH',
          can: { viewContent: false, verify: true, reviewMalware: false },
        })}
      />,
    );
    expect(screen.getByText(/Content is blocked/)).toBeInTheDocument();
    expect(screen.queryByRole('button', { name: /View and verify/ })).not.toBeInTheDocument();
  });

  it('shows the server’s reason when content cannot be served', async () => {
    const e = await evidence();
    vi.stubGlobal(
      'fetch',
      vi.fn(
        async () =>
          new Response(
            JSON.stringify({
              type: 'x',
              title: 'x',
              status: 503,
              code: 'STORAGE_UNAVAILABLE',
              detail: 'down',
            }),
            {
              status: 503,
              headers: { 'content-type': 'application/problem+json' },
            },
          ),
      ),
    );
    const user = wrap(<EvidenceViewer evidence={e} />);
    await user.click(screen.getByRole('button', { name: /View and verify/ }));
    expect(await screen.findByRole('alert')).toBeInTheDocument();
    expect(screen.getByRole('button', { name: 'Try again' })).toBeInTheDocument();
  });
});
