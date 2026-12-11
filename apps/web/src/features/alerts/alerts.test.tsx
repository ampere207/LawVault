import type { Alert, AlertList, Anomaly } from '@lawvault/api-client-ts';
import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import {
  createMemoryHistory,
  createRootRoute,
  createRoute,
  createRouter,
  RouterProvider,
} from '@tanstack/react-router';
import { render, screen, within } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';
import { installApiAuth, useSession } from '@/features/auth/session';
import { AUTH_USER, mockApi, problem } from '@/test-utils/api';
import { AlertsPanel } from './AlertsPanel';

async function wrap(ui: React.ReactNode) {
  const client = new QueryClient({
    defaultOptions: { mutations: { retry: false }, queries: { retry: false } },
  });
  const root = createRootRoute({ component: () => <>{ui}</> });
  const ev = createRoute({ getParentRoute: () => root, path: '/evidence/$evidenceId' });
  const router = createRouter({
    routeTree: root.addChildren([ev]),
    history: createMemoryHistory({ initialEntries: ['/'] }),
  });
  render(
    <QueryClientProvider client={client}>
      <RouterProvider router={router} />
    </QueryClientProvider>,
  );
  await screen.findByRole('tablist', {}, { timeout: 3000 }).catch(() => null);
  return userEvent.setup();
}

beforeEach(() => {
  installApiAuth();
  useSession.setState({ status: 'signedIn', accessToken: 'access-1', user: AUTH_USER });
});
afterEach(() => vi.unstubAllGlobals());

const flag = (over: Partial<Anomaly> = {}): Anomaly => ({
  id: '0193a1b2-0000-7000-8000-0000000000a1',
  caseId: null,
  evidence: null,
  kind: 'INSIDER_ACCESS',
  rule: 'insider-iforest:2026-12-12',
  score: 0.71,
  summary: 'Unusual access pattern on 2026-12-12 (IST), flagged for supervisor review',
  details: {
    threshold: 0.62,
    reasons: [
      { feature: 'views', label: 'evidence items viewed', value: 64, typical: 22, deviation: 4 },
      { feature: 'denies', label: 'denied requests', value: 12, typical: 2, deviation: 5 },
    ],
  },
  limitations: 'Screening signal for supervisor review, not a finding of misconduct.',
  engine: 'insider-iforest',
  modelVersion: 'insider-iforest-1.0',
  jobId: null,
  status: 'OPEN',
  reviewNote: null,
  reviewedBy: null,
  reviewedAt: null,
  createdAt: '2026-12-12T20:40:00Z',
  ...over,
});

const alert = (over: Partial<Alert>): Alert => ({
  id: '0193a1b2-0000-7000-8000-0000000000b1',
  severity: 'HIGH',
  kind: 'INSIDER_SCORE',
  message: 'Insider-threat model flagged the activity of Kavya on 2026-12-12 for review',
  caseId: null,
  evidenceId: null,
  evidenceCode: null,
  subject: { id: '0193a1b2-0000-7000-8000-0000000000c1', name: 'Kavya', roles: ['SUPERVISOR'] },
  anomaly: flag(),
  details: {},
  createdAt: '2026-12-12T20:40:00Z',
  ackAt: null,
  ackBy: null,
  ackNote: null,
  ...over,
});

const LIST: AlertList = {
  items: [
    alert({}),
    alert({
      id: '0193a1b2-0000-7000-8000-0000000000b2',
      severity: 'CRITICAL',
      kind: 'INTEGRITY_MISMATCH',
      message: 'LV-EV-2026-000001: no stored copy matches the registered SHA-256',
      subject: null,
      anomaly: null,
      evidenceId: '0193a1b2-0000-7000-8000-0000000000e1',
      evidenceCode: 'LV-EV-2026-000001',
    }),
    alert({
      id: '0193a1b2-0000-7000-8000-0000000000b3',
      severity: 'WARN',
      kind: 'STORAGE_UNAVAILABLE',
      message: 'The IPFS copy did not answer (outage, not data loss)',
      subject: null,
      anomaly: null,
    }),
  ],
  counts: { open: 3, openHigh: 2 },
};

describe('AlertsPanel', () => {
  it('shows each kind distinctly and an insider flag with its reasons, as a suggestion', async () => {
    mockApi({ 'GET /alerts?status=open&limit=100': { status: 200, body: LIST } });
    await wrap(<AlertsPanel canRun canReview />);
    expect(await screen.findByRole('article', { name: 'Critical: Hash mismatch' })).toBeTruthy();
    expect(screen.getByRole('article', { name: 'Warning: Storage not answering' })).toBeTruthy();
    const insider = screen.getByRole('article', { name: 'High: Unusual access pattern' });
    expect(within(insider).getByText('Flagged for review')).toBeTruthy();
    expect(within(insider).getByText('evidence items viewed')).toBeTruthy();
    expect(within(insider).getByText('64')).toBeTruthy();
    expect(within(insider).getByText(/not a finding of misconduct/)).toBeTruthy();
    expect(screen.getByRole('tab', { name: 'Open (3)' })).toBeTruthy();
    expect(screen.queryByText(/guilty|proven|malicious/i)).toBeNull();
  });

  it('requires a note to review, and reports a refused self-review', async () => {
    const { calls } = mockApi({
      'GET /alerts?status=open&limit=100': { status: 200, body: { ...LIST, items: [alert({})] } },
      'POST /anomalies/0193a1b2-0000-7000-8000-0000000000a1/review': problem(403, 'FORBIDDEN'),
    });
    const user = await wrap(<AlertsPanel canRun canReview />);
    await screen.findByRole('article', { name: 'High: Unusual access pattern' });
    await user.click(screen.getByRole('button', { name: 'Escalate for follow-up' }));
    expect(screen.getByRole('alert').textContent).toMatch(/short note/);
    expect(calls.filter((c) => c.method === 'POST')).toHaveLength(0);
    await user.type(screen.getByLabelText('Review note (required)'), 'Speak to the officer');
    await user.click(screen.getByRole('button', { name: 'Escalate for follow-up' }));
    const post = calls.find((c) => c.method === 'POST');
    expect(post?.body).toEqual({ decision: 'ESCALATE', note: 'Speak to the officer' });
    expect(await screen.findByRole('alert')).toBeTruthy();
  });

  it('acknowledges without an optimistic update and hides review for non-reviewers', async () => {
    let acked = false;
    const { calls } = mockApi({
      'GET /alerts?status=open&limit=100': () => ({
        status: 200,
        body: acked ? { items: [], counts: { open: 0, openHigh: 0 } } : LIST,
      }),
      'POST /alerts/0193a1b2-0000-7000-8000-0000000000b2/ack': () => {
        acked = true;
        return { status: 200, body: { ...LIST.items[1], ackAt: '2026-12-12T21:00:00Z' } };
      },
    });
    const user = await wrap(<AlertsPanel canRun={false} canReview={false} />);
    const card = await screen.findByRole('article', { name: 'Critical: Hash mismatch' });
    expect(screen.queryByRole('button', { name: /Run access scoring/ })).toBeNull();
    expect(screen.queryByRole('button', { name: /Run checks now/ })).toBeNull();
    expect(screen.queryByRole('button', { name: 'Confirm concern' })).toBeNull();
    expect(screen.getByText(/A supervisor other than the person flagged/)).toBeTruthy();
    await user.click(within(card).getByRole('button', { name: 'Acknowledge' }));
    expect(calls.some((c) => c.path.endsWith('/ack'))).toBe(true);
    expect(await screen.findByText('No open alerts')).toBeTruthy();
  });

  it('shows the §11.7 rule kinds and runs the checks, reporting a ledger outage as an outage', async () => {
    const rules: AlertList = {
      items: [
        alert({
          id: '0193a1b2-0000-7000-8000-0000000000d1',
          severity: 'CRITICAL',
          kind: 'LEDGER_DIVERGENCE',
          message: 'LV-EV-2026-000002: the SHA-256 in Postgres differs from the ledger record',
          subject: null,
          anomaly: null,
        }),
        alert({
          id: '0193a1b2-0000-7000-8000-0000000000d2',
          severity: 'WARN',
          kind: 'TRANSFER_NOT_ACCEPTED',
          message: 'LV-EV-2026-000003: transfer #2 to FSL not accepted after 49 h',
          subject: null,
          anomaly: null,
        }),
        alert({
          id: '0193a1b2-0000-7000-8000-0000000000d3',
          severity: 'INFO',
          kind: 'APPROVAL_PENDING',
          message: 'LV-EV-2026-000004: TRANSFER approval waiting 25 h for a decision',
          subject: null,
          anomaly: null,
        }),
        alert({
          id: '0193a1b2-0000-7000-8000-0000000000d4',
          severity: 'WARN',
          kind: 'ANCHOR_FAILED',
          message: 'Anchor batch 12 (POLYGON_AMOY) failed',
          subject: null,
          anomaly: null,
        }),
      ],
      counts: { open: 4, openHigh: 1 },
    };
    const { calls } = mockApi({
      'GET /alerts?status=open&limit=100': { status: 200, body: rules },
      'POST /admin/alerts/run': {
        status: 200,
        body: {
          approvalsPending: 1,
          transfersNotAccepted: 0,
          anchorFailures: 0,
          ledgerRefusals: 0,
          reconcile: { checked: 3, diverged: 0, unavailable: true },
        },
      },
    });
    const user = await wrap(<AlertsPanel canRun canReview />);
    expect(
      await screen.findByRole('article', { name: 'Critical: Ledger and database disagree' }),
    ).toBeTruthy();
    expect(screen.getByRole('article', { name: 'Warning: Transfer not accepted' })).toBeTruthy();
    expect(screen.getByRole('article', { name: 'Info: Approval waiting' })).toBeTruthy();
    expect(screen.getByRole('article', { name: 'Warning: Public anchor failed' })).toBeTruthy();
    await user.click(screen.getByRole('button', { name: 'Run checks now' }));
    expect(calls.find((c) => c.method === 'POST')?.body).toEqual({ reconcile: true });
    const status = await screen.findByText(/Checks done: 1 new alert/);
    expect(status.textContent).toMatch(/an outage, not a mismatch/);
  });

  it('shows the access-denied state', async () => {
    mockApi({ 'GET /alerts?status=open&limit=100': problem(403, 'FORBIDDEN') });
    await wrap(<AlertsPanel canRun canReview />);
    expect(await screen.findByText('You don’t have access')).toBeTruthy();
  });
});
