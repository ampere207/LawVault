import type { Anchor } from '@lawvault/api-client-ts';
import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import { render, screen } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';
import { installApiAuth, useSession } from '@/features/auth/session';
import { AUTH_USER, mockApi } from '@/test-utils/api';
import { AnchorsPanel } from './AnchorsPanel';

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

const TX = `0x${'cf'.repeat(32)}`;
const A: Anchor = {
  id: '0193a1b2-0000-7000-8000-0000000000a1',
  batchId: 3,
  merkleRoot: 'a'.repeat(64),
  eventCount: 59,
  fromBlock: 10,
  toBlock: 40,
  network: 'POLYGON_AMOY',
  status: 'RECORDED',
  txHash: TX,
  chainId: 80002,
  contract: `0x${'51'.repeat(20)}`,
  chainBlockNumber: 1234,
  explorerUrl: `https://amoy.polygonscan.com/tx/${TX}`,
  ots: null,
  leafKinds: { custody: 57, dossier: 0, auditBatch: 2 },
  attempts: 1,
  lastError: null,
  ledgerTxId: 'ledger-tx-1',
  createdAt: '2026-12-08T09:00:00Z',
  submittedAt: '2026-12-08T09:00:01Z',
  confirmedAt: '2026-12-08T09:00:20Z',
  recordedAt: '2026-12-08T09:00:22Z',
};
const LIST = { mode: 'amoy', intervalSeconds: 3600, unanchoredEvents: 4 };

describe('AnchorsPanel', () => {
  it('lists batches with their state and explorer link', async () => {
    mockApi({ 'GET /anchors?limit=50': { status: 200, body: { ...LIST, items: [A] } } });
    wrap(<AnchorsPanel canRun={false} />);
    expect(await screen.findByText('Batch 3')).toBeInTheDocument();
    expect(screen.getByText('Anchored and recorded')).toBeInTheDocument();
    expect(screen.getByRole('link', { name: new RegExp(TX) })).toHaveAttribute(
      'href',
      `https://amoy.polygonscan.com/tx/${TX}`,
    );
    expect(screen.getByText(/4 ledger event\(s\) waiting/)).toBeInTheDocument();
    expect(screen.queryByRole('button', { name: /anchor now/i })).toBeNull();
  });

  it('a failed batch says it needs a person; a development batch says it was not published', async () => {
    mockApi({
      'GET /anchors?limit=50': {
        status: 200,
        body: {
          ...LIST,
          items: [
            { ...A, status: 'FAILED', lastError: 'batch 3 already holds a different root' },
            {
              ...A,
              id: `${A.id.slice(0, -1)}2`,
              batchId: 2,
              network: 'NOOP',
              txHash: null,
              explorerUrl: null,
            },
          ],
        },
      },
    });
    wrap(<AnchorsPanel canRun={false} />);
    expect(await screen.findByText('Failed, needs a person')).toBeInTheDocument();
    expect(screen.getByText(/different root/)).toBeInTheDocument();
    expect(screen.getByText(/Not published \(development mode\)/)).toBeInTheDocument();
  });

  it('Anchor now reports the new batch', async () => {
    mockApi({
      'GET /anchors?limit=50': { status: 200, body: { ...LIST, items: [] } },
      'POST /admin/anchors/run': { status: 200, body: { anchor: { ...A, status: 'SUBMITTED' } } },
    });
    const user = wrap(<AnchorsPanel canRun />);
    expect(await screen.findByText('No anchor batch yet')).toBeInTheDocument();
    await user.click(screen.getByRole('button', { name: /anchor now/i }));
    expect(await screen.findByText('Batch 3 built with 59 event(s).')).toBeInTheDocument();
  });

  it('labels audit-batch leaves and shows the OpenTimestamps state honestly', async () => {
    mockApi({
      'GET /anchors?limit=50': {
        status: 200,
        body: {
          ...LIST,
          mode: 'ots',
          items: [
            {
              ...A,
              network: 'OTS',
              txHash: null,
              explorerUrl: null,
              ots: { bitcoinHeight: 979325, checkedAt: '2026-12-12T18:40:42Z' },
            },
            {
              ...A,
              id: `${A.id.slice(0, -1)}2`,
              batchId: 2,
              network: 'OTS',
              txHash: null,
              explorerUrl: null,
              ots: { bitcoinHeight: null, checkedAt: null },
            },
          ],
        },
      },
    });
    wrap(<AnchorsPanel canRun={false} />);
    expect(
      await screen.findByText('Bitcoin block 979325, read from the receipt'),
    ).toBeInTheDocument();
    expect(screen.getByText(/Calendar receipt only/)).toBeInTheDocument();
    expect(screen.getAllByText('57 custody event(s) · 2 audit-batch root(s)')).toHaveLength(2);
    const links = screen.getAllByRole('link', { name: /download \.ots receipt/i });
    expect(links[0]).toHaveAttribute('href', '/api/v1/public/anchors/3/ots');
  });
});
