import type { AuditBatch, AuditBatchReport } from '@lawvault/api-client-ts';
import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import { render, screen } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';
import { installApiAuth, useSession } from '@/features/auth/session';
import { AUTH_USER, mockApi } from '@/test-utils/api';
import { AuditBatchesPanel, BatchVerifyResult } from './AuditBatchesPanel';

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

const B: AuditBatch = {
  id: '0193a1b2-0000-7000-8000-0000000000b1',
  number: 4,
  fromSeq: '1501',
  toSeq: '2000',
  eventCount: 500,
  merkleRoot: 'b'.repeat(64),
  status: 'RECORDED',
  ledgerTxId: 'ledger-tx-4',
  lastError: null,
  createdAt: '2026-12-12T18:00:00Z',
  recordedAt: '2026-12-12T18:00:03Z',
};
const OK: AuditBatchReport = {
  batch: B,
  eventsFound: 500,
  recomputedRoot: B.merkleRoot,
  rootMatches: true,
  chain: { valid: true, firstBrokenSeq: null },
  ledger: { state: 'MATCHES', merkleRoot: B.merkleRoot },
  valid: true,
};

describe('BatchVerifyResult', () => {
  it('an unreachable ledger is "not checked", never a mismatch', () => {
    render(
      <BatchVerifyResult
        report={{ ...OK, valid: false, ledger: { state: 'UNAVAILABLE', merkleRoot: null } }}
      />,
    );
    expect(screen.getByText('Not fully checked: see below.')).toBeInTheDocument();
    expect(screen.getByText(/could not be asked, so this was not checked/)).toBeInTheDocument();
    expect(screen.queryByText(/Mismatch/)).toBeNull();
  });

  it('a broken chain names the first changed event and says to escalate', () => {
    render(
      <BatchVerifyResult
        report={{ ...OK, valid: false, chain: { valid: false, firstBrokenSeq: '1777' } }}
      />,
    );
    expect(screen.getByText('Mismatch: escalate, do not overwrite.')).toBeInTheDocument();
    expect(screen.getByText(/Broken at event 1777/)).toBeInTheDocument();
    // The other two results are still shown on their own.
    expect(screen.getByText(/equals the frozen root/)).toBeInTheDocument();
    expect(screen.getByText('The ledger holds the same root.')).toBeInTheDocument();
  });
});

describe('AuditBatchesPanel', () => {
  it('lists batches, verifies one on demand, and cuts a batch', async () => {
    let cut = false;
    mockApi({
      'GET /audit/batches?limit=50': () => ({
        status: 200,
        body: {
          items: cut ? [{ ...B, id: `${B.id.slice(0, -1)}2`, number: 5 }, B] : [B],
          unbatchedEvents: cut ? 0 : 12,
        },
      }),
      [`GET /audit/batches/${B.id}/verify`]: { status: 200, body: OK },
      'POST /audit/batches/run': () => {
        cut = true;
        return { status: 200, body: { batches: [{ ...B, number: 5 }] } };
      },
    });
    const user = wrap(<AuditBatchesPanel />);
    expect(await screen.findByText('Batch 4')).toBeInTheDocument();
    expect(screen.getByText('12 audit event(s) waiting for the next batch')).toBeInTheDocument();
    await user.click(screen.getByRole('button', { name: 'Verify' }));
    expect(
      await screen.findByText('Verified: unchanged since it was batched.'),
    ).toBeInTheDocument();
    await user.click(screen.getByRole('button', { name: /cut batch now/i }));
    expect(await screen.findByText('Cut 1 batch(es): 5.')).toBeInTheDocument();
    expect(await screen.findByText('Batch 5')).toBeInTheDocument();
  });
});
