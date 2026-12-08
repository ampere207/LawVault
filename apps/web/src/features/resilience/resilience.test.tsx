import type { Recovery, ResilienceDashboard, StoredCopy } from '@lawvault/api-client-ts';
import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import { render, screen, within } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';
import { installApiAuth, useSession } from '@/features/auth/session';
import { AUTH_USER, mockApi } from '@/test-utils/api';
import { ResiliencePanel } from './ResiliencePanel';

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

const ME = AUTH_USER.id;
const OTHER = '0193a1b2-0000-7000-8000-0000000000ff';
const copy = (over: Partial<StoredCopy>): StoredCopy => ({
  id: '0193a1b2-0000-7000-8000-0000000000c1',
  evidenceId: '0193a1b2-0000-7000-8000-0000000000e1',
  evidenceCode: 'LV-EV-2026-000001',
  backend: 'S3',
  isPrimary: false,
  state: 'MISSING',
  stateSince: '2026-12-08T09:00:00Z',
  lastCheckedAt: '2026-12-08T09:00:00Z',
  lastVerifiedAt: null,
  recoverable: true,
  pendingRecoveryId: null,
  ...over,
});
const recovery = (over: Partial<Recovery>): Recovery => ({
  id: '0193a1b2-0000-7000-8000-0000000000r1',
  evidenceId: '0193a1b2-0000-7000-8000-0000000000e1',
  evidenceCode: 'LV-EV-2026-000001',
  storageObjectId: '0193a1b2-0000-7000-8000-0000000000c1',
  backend: 'S3',
  condition: 'CORRUPT',
  reason: 'Replica hash mismatch',
  status: 'PENDING',
  requestedBy: { id: OTHER, name: 'Kavya', username: 'kavya.supervisor', org: 'POLICE' },
  requestedAt: '2026-12-08T09:05:00Z',
  decidedBy: null,
  decidedAt: null,
  decisionNote: null,
  newStorageObjectId: null,
  recoveredSha256: null,
  failureCode: null,
  executedAt: null,
  ...over,
});
const DASH: ResilienceDashboard = {
  grid: [
    { backend: 'IPFS', healthy: 10, unavailable: 2, missing: 0, corrupt: 0 },
    { backend: 'S3', healthy: 9, unavailable: 0, missing: 1, corrupt: 1 },
  ],
  lastAvailabilityScan: null,
  lastIntegrityScan: null,
  intervals: { availabilitySeconds: 900, integritySeconds: 86400 },
  problems: [],
  recoveries: [],
};

describe('ResiliencePanel', () => {
  it('names an outage, a missing object and a hash mismatch differently', async () => {
    mockApi({
      'GET /admin/resilience': {
        status: 200,
        body: {
          ...DASH,
          problems: [
            copy({ id: 'a', backend: 'IPFS', state: 'UNAVAILABLE', recoverable: false }),
            copy({ id: 'b', state: 'MISSING' }),
            copy({ id: 'c', state: 'CORRUPT', recoverable: false }),
          ],
        },
      },
    });
    wrap(<ResiliencePanel canOperate canApprove={false} userId={ME} />);
    const list = within(await screen.findByRole('region', { name: 'Copies needing attention' }));
    expect(list.getByText('Unavailable')).toBeInTheDocument();
    expect(list.getByText('Missing')).toBeInTheDocument();
    expect(list.getByText('Hash mismatch')).toBeInTheDocument();
    expect(screen.getByText(/wait for the store/)).toBeInTheDocument();
    expect(screen.getByText(/No healthy copy to recover from/)).toBeInTheDocument();
    // Only the recoverable missing copy offers recovery.
    expect(screen.getAllByRole('button', { name: 'Request recovery' })).toHaveLength(1);
  });

  it('requests a recovery with a reason', async () => {
    const { calls } = mockApi({
      'GET /admin/resilience': { status: 200, body: { ...DASH, problems: [copy({})] } },
      'POST /admin/resilience/recoveries': { status: 201, body: recovery({}) },
    });
    const user = wrap(<ResiliencePanel canOperate canApprove={false} userId={ME} />);
    await user.click(await screen.findByRole('button', { name: 'Request recovery' }));
    const submit = screen.getByRole('button', { name: 'Request recovery' });
    expect(submit).toBeDisabled();
    await user.type(screen.getByLabelText('Why restore this copy?'), 'Replica gone after scan');
    await user.click(submit);
    await vi.waitFor(() =>
      expect(calls.find((c) => c.method === 'POST')?.body).toEqual({
        storageObjectId: '0193a1b2-0000-7000-8000-0000000000c1',
        reason: 'Replica gone after scan',
      }),
    );
  });

  it('a supervisor decides other people’s requests, never their own', async () => {
    mockApi({
      'GET /admin/resilience': {
        status: 200,
        body: {
          ...DASH,
          recoveries: [
            recovery({}),
            recovery({
              id: 'mine',
              evidenceCode: 'LV-EV-2026-000002',
              requestedBy: { id: ME, name: 'Asha Rao', username: 'asha', org: 'POLICE' },
            }),
          ],
        },
      },
    });
    wrap(<ResiliencePanel canOperate canApprove userId={ME} />);
    expect(await screen.findByText(/You requested this/)).toBeInTheDocument();
    expect(screen.getAllByRole('button', { name: 'Approve and restore' })).toHaveLength(1);
  });

  it('shows an executed recovery with the read-back hash', async () => {
    mockApi({
      'GET /admin/resilience': {
        status: 200,
        body: {
          ...DASH,
          recoveries: [
            recovery({
              status: 'EXECUTED',
              decidedBy: { id: ME, name: 'Rohan', username: 'rohan', org: 'POLICE' },
              decidedAt: '2026-12-08T09:06:00Z',
              recoveredSha256: 'b'.repeat(64),
            }),
          ],
        },
      },
    });
    wrap(<ResiliencePanel canOperate={false} canApprove={false} userId={ME} />);
    expect(await screen.findByText('Restored and read back')).toBeInTheDocument();
    expect(screen.getByText(/Restored copy hash/)).toBeInTheDocument();
    expect(screen.queryByRole('button', { name: /check hashes/i })).toBeNull();
  });
});
