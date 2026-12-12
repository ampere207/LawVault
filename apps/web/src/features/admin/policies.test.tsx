import type { ApprovalPolicy } from '@lawvault/api-client-ts';
import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import { render, screen, within } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';
import { installApiAuth, useSession } from '@/features/auth/session';
import { AUTH_USER, mockApi, problem } from '@/test-utils/api';
import { ApprovalPoliciesPanel } from './ApprovalPoliciesPanel';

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

const P = (kind: ApprovalPolicy['kind'], n = 1, ttl = 72): ApprovalPolicy => ({
  kind,
  requiredApprovers: n,
  ttlHours: ttl,
  minimumApprovers: 1,
  updatedAt: '2026-12-12T10:00:00Z',
  updatedBy: null,
});
const LIST = {
  items: [P('TRANSFER'), P('DISPOSITION', 2)],
  maxApprovers: 5,
  maxTtlHours: 72,
};

describe('ApprovalPoliciesPanel', () => {
  it('supervisors see the policies read-only', async () => {
    mockApi({ 'GET /approval-policies': { status: 200, body: LIST } });
    wrap(<ApprovalPoliciesPanel canEdit={false} />);
    const row = (await screen.findByText('Transfer to another organisation')).closest(
      'tr',
    ) as HTMLElement;
    expect(within(row).getByText('3 days')).toBeInTheDocument();
    expect(screen.queryByRole('button', { name: /change policy/i })).toBeNull();
  });

  it('a change needs a reason, is sent as typed, and shows only after the server agrees', async () => {
    let saved = false;
    const api = mockApi({
      'GET /approval-policies': () => ({
        status: 200,
        body: saved ? { ...LIST, items: [P('TRANSFER', 2, 24), LIST.items[1]] } : LIST,
      }),
      'PATCH /approval-policies/TRANSFER': () => {
        saved = true;
        return { status: 200, body: P('TRANSFER', 2, 24) };
      },
    });
    const user = wrap(<ApprovalPoliciesPanel canEdit />);
    await user.click(
      await screen.findByRole('button', {
        name: 'Change policy: Transfer to another organisation',
      }),
    );
    const approvers = screen.getByLabelText(/Approvers needed/);
    await user.clear(approvers);
    await user.type(approvers, '2');
    const ttl = screen.getByLabelText(/Request open for/);
    await user.clear(ttl);
    await user.type(ttl, '24');
    const save = screen.getByRole('button', { name: 'Save policy' });
    expect(save).toBeDisabled();
    await user.type(screen.getByLabelText(/Reason/), 'Two supervisors per SOP');
    await user.click(save);
    expect(await screen.findByText('1 day')).toBeInTheDocument();
    expect(api.calls.find((c) => c.method === 'PATCH')?.body).toEqual({
      requiredApprovers: 2,
      ttlHours: 24,
      reason: 'Two supervisors per SOP',
    });
  });

  it('refuses fewer approvers than the chaincode minimum before sending', async () => {
    mockApi({ 'GET /approval-policies': { status: 200, body: LIST } });
    const user = wrap(<ApprovalPoliciesPanel canEdit />);
    await user.click(
      await screen.findByRole('button', { name: 'Change policy: Disposition (return or destroy)' }),
    );
    const approvers = screen.getByLabelText(/Approvers needed/);
    await user.clear(approvers);
    await user.type(approvers, '0');
    await user.type(screen.getByLabelText(/Reason/), 'Lower it please');
    expect(screen.getByRole('button', { name: 'Save policy' })).toBeDisabled();
  });

  it('a refused save says why and keeps the dialog open', async () => {
    mockApi({
      'GET /approval-policies': { status: 200, body: LIST },
      'PATCH /approval-policies/TRANSFER': problem(403, 'FORBIDDEN'),
    });
    const user = wrap(<ApprovalPoliciesPanel canEdit />);
    await user.click(
      await screen.findByRole('button', {
        name: 'Change policy: Transfer to another organisation',
      }),
    );
    const ttl = screen.getByLabelText(/Request open for/);
    await user.clear(ttl);
    await user.type(ttl, '48');
    await user.type(screen.getByLabelText(/Reason/), 'Shorter window');
    await user.click(screen.getByRole('button', { name: 'Save policy' }));
    expect(await screen.findByRole('alert')).toBeInTheDocument();
    expect(screen.getByRole('button', { name: 'Save policy' })).toBeInTheDocument();
  });

  it('shows the permission state when the API refuses the list', async () => {
    mockApi({ 'GET /approval-policies': problem(403, 'FORBIDDEN') });
    wrap(<ApprovalPoliciesPanel canEdit={false} />);
    expect(await screen.findByText(/don’t have access/)).toBeInTheDocument();
  });
});
