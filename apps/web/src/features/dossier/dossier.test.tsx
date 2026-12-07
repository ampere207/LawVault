import type { Dossier } from '@lawvault/api-client-ts';
import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import { render, screen } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { createHash } from 'node:crypto';
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';
import { installApiAuth, useSession } from '@/features/auth/session';
import { AUTH_USER, mockApi } from '@/test-utils/api';
import { DossierPanel } from './DossierPanel';

const CASE = '0193a1b2-0000-7000-8000-0000000000c1';
const DOS = '0193a1b2-0000-7000-8000-0000000000d1';
// mockApi serves JSON: the "PDF" bytes are the JSON encoding of this string.
const PDF_BODY = 'pdf-bytes';
const PDF_SHA = createHash('sha256').update(JSON.stringify(PDF_BODY)).digest('hex');

function wrap(ui: React.ReactNode) {
  const client = new QueryClient({
    defaultOptions: { mutations: { retry: false }, queries: { retry: false } },
  });
  render(<QueryClientProvider client={client}>{ui}</QueryClientProvider>);
  return userEvent.setup();
}

beforeEach(() => {
  installApiAuth();
  useSession.setState({ status: 'signedIn', accessToken: 'access-1', user: AUTH_USER });
});
afterEach(() => vi.unstubAllGlobals());

const D: Dossier = {
  id: DOS,
  code: 'LV-DOS-2026-0001',
  caseId: CASE,
  status: 'REGISTERED',
  evidenceCount: 2,
  ruleSet: 'compliance-2026.12.1',
  generator: 'lawvault-dossier/1.0.0',
  contentSha256: 'c'.repeat(64),
  pdfSha256: PDF_SHA,
  pdfSize: 2048,
  manifestSha256: 'b'.repeat(64),
  keyId: 'abcd1234abcd1234',
  signerCertSha256: 'd'.repeat(64),
  blockers: 1,
  warnings: 2,
  tsa: null,
  registeredTxId: 'tx-123',
  registeredAt: '2026-12-08T09:00:00Z',
  createdBy: {
    id: AUTH_USER.id,
    name: 'Meera Iyer',
    username: 'meera.investigator',
    org: 'POLICE',
  },
  createdAt: '2026-12-08T09:00:00Z',
  verifyUrl: 'http://localhost:4174/v/token',
};

describe('DossierPanel', () => {
  it('lists dossiers with ledger state, flag counts and a missing trusted time shown as missing', async () => {
    mockApi({ [`GET /cases/${CASE}/dossiers`]: { status: 200, body: { items: [D] } } });
    wrap(<DossierPanel caseId={CASE} canGenerate={false} />);
    expect(await screen.findByText('LV-DOS-2026-0001')).toBeInTheDocument();
    expect(screen.getByText('Registered on ledger')).toBeInTheDocument();
    expect(screen.getByText('1 blocker')).toBeInTheDocument();
    expect(screen.getByText('2 warnings')).toBeInTheDocument();
    expect(screen.getByText('No RFC 3161 timestamp')).toBeInTheDocument();
    expect(screen.getByText(/not a CCA-licensed one/)).toBeInTheDocument();
    expect(screen.queryByRole('button', { name: /Generate dossier/ })).not.toBeInTheDocument();
  });

  it('generates with an idempotency key', async () => {
    let listed: Dossier[] = [];
    const { calls } = mockApi({
      [`GET /cases/${CASE}/dossiers`]: () => ({ status: 200, body: { items: listed } }),
      [`POST /cases/${CASE}/dossiers`]: () => {
        listed = [D];
        return { status: 201, body: D };
      },
    });
    const user = wrap(<DossierPanel caseId={CASE} canGenerate />);
    expect(await screen.findByText('No dossier yet')).toBeInTheDocument();
    await user.click(screen.getByRole('button', { name: /Generate dossier/ }));
    expect(await screen.findByText('LV-DOS-2026-0001')).toBeInTheDocument();
    const post = calls.find((c) => c.method === 'POST');
    expect(post?.headers.get('Idempotency-Key')).toMatch(/[0-9a-f-]{36}/);
  });

  it('re-hashes the PDF before saving and refuses a copy that does not match', async () => {
    const createObjectURL = vi.fn(() => 'blob:x');
    vi.stubGlobal('URL', Object.assign(URL, { createObjectURL, revokeObjectURL: vi.fn() }));
    mockApi({
      [`GET /cases/${CASE}/dossiers`]: {
        status: 200,
        body: {
          items: [D, { ...D, id: 'x', code: 'LV-DOS-2026-0002', pdfSha256: 'a'.repeat(64) }],
        },
      },
      [`GET /dossiers/${DOS}/pdf`]: { status: 200, body: PDF_BODY },
      [`GET /dossiers/x/pdf`]: { status: 200, body: PDF_BODY },
    });
    const user = wrap(<DossierPanel caseId={CASE} canGenerate={false} />);
    const pdfButtons = await screen.findAllByRole('button', { name: 'PDF' });
    await user.click(pdfButtons[0] as HTMLElement);
    expect(await screen.findByText(/it matches the registered hash/)).toBeInTheDocument();
    expect(createObjectURL).toHaveBeenCalledTimes(1);
    await user.click(pdfButtons[1] as HTMLElement);
    expect(await screen.findByText(/does not match its registered hash/)).toBeInTheDocument();
    expect(createObjectURL).toHaveBeenCalledTimes(1);
  });
});
