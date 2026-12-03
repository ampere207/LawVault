import type { UserSummary } from '@lawvault/api-client-ts';
import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import { render, screen, within } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';
import { AUTH_USER, mockApi, problem } from '@/test-utils/api';
import { installApiAuth, useSession } from '@/features/auth/session';
import { CreateUserDialog } from './CreateUserDialog';
import { UsersTable } from './UsersTable';

const MEERA: UserSummary = {
  id: '0193a1b2-0000-7000-8000-000000000002',
  username: 'meera.investigator',
  name: 'Meera Iyer',
  email: 'meera@police.example',
  org: 'POLICE',
  roles: ['INVESTIGATOR'],
  status: 'ACTIVE',
  mfaEnrolled: true,
  lastLoginAt: '2026-12-01T09:30:00Z',
};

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

describe('UsersTable', () => {
  it('lists users with org, roles, status and last sign-in in IST', () => {
    wrap(
      <UsersTable
        users={[
          MEERA,
          {
            ...MEERA,
            id: 'x',
            name: 'Ravi',
            lastLoginAt: null,
            status: 'SUSPENDED',
            mfaEnrolled: false,
          },
        ]}
      />,
    );
    const rows = screen.getAllByRole('row');
    expect(rows).toHaveLength(3);
    const meera = within(rows[1] as HTMLElement);
    expect(meera.getByText('Meera Iyer')).toBeInTheDocument();
    expect(meera.getByText('Investigator')).toBeInTheDocument();
    expect(meera.getByText('Active')).toBeInTheDocument();
    expect(meera.getByText('01 Dec 2026, 15:00:00 IST')).toBeInTheDocument();
    const ravi = within(rows[2] as HTMLElement);
    expect(ravi.getByText('Never')).toBeInTheDocument();
    expect(ravi.getByText('Suspended')).toBeInTheDocument();
    expect(ravi.getByText('Not set up yet')).toBeInTheDocument();
  });

  it('suspends only after confirmation and server success (no optimistic update)', async () => {
    let release: () => void = () => undefined;
    const { calls } = mockApi({
      [`PATCH /admin/users/${MEERA.id}`]: () =>
        new Promise((r) => {
          release = () => r({ status: 200, body: { ...MEERA, status: 'SUSPENDED' } });
        }),
      'GET /admin/users': { status: 200, body: { items: [] } },
    });
    const user = wrap(<UsersTable users={[MEERA]} />);
    await user.click(screen.getByRole('button', { name: 'Actions for Meera Iyer' }));
    await user.click(await screen.findByRole('menuitem', { name: /Suspend/ }));
    const dialog = await screen.findByRole('dialog', { name: 'Suspend Meera Iyer?' });
    await user.click(within(dialog).getByRole('button', { name: 'Suspend' }));
    expect(await within(dialog).findByRole('button', { name: 'Suspending…' })).toBeDisabled();
    expect(screen.getByText('Active')).toBeInTheDocument(); // unchanged until the server answers
    release();
    await vi.waitFor(() => expect(screen.queryByRole('dialog')).not.toBeInTheDocument());
    expect(calls.find((c) => c.method === 'PATCH')?.body).toEqual({ status: 'SUSPENDED' });
  });

  it('does not offer to suspend yourself', async () => {
    mockApi({});
    const user = wrap(<UsersTable users={[{ ...MEERA, id: AUTH_USER.id, name: 'Asha Rao' }]} />);
    await user.click(screen.getByRole('button', { name: 'Actions for Asha Rao' }));
    expect(await screen.findByRole('menuitem', { name: /Suspend/ })).toHaveAttribute(
      'data-disabled',
    );
  });
});

describe('CreateUserDialog', () => {
  it('validates with the generated schema, then creates with an Idempotency-Key', async () => {
    const { calls } = mockApi({
      'POST /admin/users': { status: 201, body: MEERA },
      'GET /admin/users': { status: 200, body: { items: [MEERA] } },
    });
    const user = wrap(<CreateUserDialog />);
    await user.click(screen.getByRole('button', { name: 'Create user' }));
    const dialog = await screen.findByRole('dialog', { name: 'Create user' });
    await user.click(within(dialog).getByRole('button', { name: 'Create user' }));
    expect(await within(dialog).findByText('Choose at least one role.')).toBeInTheDocument();
    expect(calls).toHaveLength(0);

    await user.type(within(dialog).getByLabelText('Full name'), 'Meera Iyer');
    await user.type(within(dialog).getByLabelText('Username'), 'meera.investigator');
    await user.type(within(dialog).getByLabelText('Email'), 'meera@police.example');
    await user.click(within(dialog).getByLabelText('Investigator'));
    await user.type(within(dialog).getByLabelText('Initial password'), 'a-long-initial-pass');
    await user.click(within(dialog).getByRole('button', { name: 'Create user' }));

    await vi.waitFor(() => expect(screen.queryByRole('dialog')).not.toBeInTheDocument());
    const post = calls.find((c) => c.method === 'POST');
    expect(post?.headers.get('idempotency-key')).toMatch(/^[0-9a-f-]{36}$/);
    expect(post?.body).toEqual({
      username: 'meera.investigator',
      name: 'Meera Iyer',
      email: 'meera@police.example',
      org: 'POLICE',
      roles: ['INVESTIGATOR'],
      password: 'a-long-initial-pass',
    });
  });

  it('keeps the dialog open and explains a taken username', async () => {
    mockApi({ 'POST /admin/users': problem(409, 'USERNAME_TAKEN') });
    const user = wrap(<CreateUserDialog />);
    await user.click(screen.getByRole('button', { name: 'Create user' }));
    const dialog = await screen.findByRole('dialog');
    await user.type(within(dialog).getByLabelText('Full name'), 'Meera Iyer');
    await user.type(within(dialog).getByLabelText('Username'), 'meera.investigator');
    await user.type(within(dialog).getByLabelText('Email'), 'meera@police.example');
    await user.click(within(dialog).getByLabelText('Investigator'));
    await user.type(within(dialog).getByLabelText('Initial password'), 'a-long-initial-pass');
    await user.click(within(dialog).getByRole('button', { name: 'Create user' }));
    expect(await within(dialog).findByRole('alert')).toHaveTextContent('already in use');
  });
});
