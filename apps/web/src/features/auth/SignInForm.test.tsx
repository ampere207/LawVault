import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import { render, screen } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';
import { mockApi, problem, TOKENS } from '@/test-utils/api';
import { installApiAuth } from './session';
import { SignInForm } from './SignInForm';

function setup() {
  const onSignedIn = vi.fn();
  const client = new QueryClient({ defaultOptions: { mutations: { retry: false } } });
  render(
    <QueryClientProvider client={client}>
      <SignInForm onSignedIn={onSignedIn} />
    </QueryClientProvider>,
  );
  return { onSignedIn, user: userEvent.setup() };
}

async function enterCredentials(user: ReturnType<typeof userEvent.setup>) {
  await user.type(screen.getByLabelText('Username'), 'meera.investigator');
  await user.type(screen.getByLabelText('Password'), 'correct horse battery');
  await user.click(screen.getByRole('button', { name: 'Continue' }));
}

beforeEach(() => installApiAuth());
afterEach(() => vi.unstubAllGlobals());

describe('SignInForm', () => {
  it('signs in with password then TOTP', async () => {
    const { calls } = mockApi({
      'POST /auth/login': { status: 200, body: { stage: 'MFA_VERIFY', mfaToken: 'mfa-1' } },
      'POST /auth/mfa/verify': { status: 200, body: TOKENS },
    });
    const { onSignedIn, user } = setup();
    await enterCredentials(user);
    await user.type(await screen.findByLabelText('Authenticator code'), '12 34 56');
    await user.click(screen.getByRole('button', { name: 'Sign in' }));

    expect(onSignedIn).toHaveBeenCalledWith(TOKENS);
    expect(calls[0]?.body).toEqual({
      username: 'meera.investigator',
      password: 'correct horse battery',
    });
    expect(calls[1]?.body).toEqual({ mfaToken: 'mfa-1', code: '123456' });
  });

  it('enrols the authenticator on first sign-in and shows the manual key', async () => {
    mockApi({
      'POST /auth/login': { status: 200, body: { stage: 'MFA_ENROLL', mfaToken: 'mfa-1' } },
      'POST /auth/mfa/enroll': {
        status: 200,
        body: {
          otpauthUri: 'otpauth://totp/LawVault:meera?secret=JBSWY3DPEHPK3PXP&issuer=LawVault',
          secret: 'JBSWY3DPEHPK3PXP',
          issuer: 'LawVault',
          account: 'meera',
        },
      },
      'POST /auth/mfa/verify': { status: 200, body: TOKENS },
    });
    const { onSignedIn, user } = setup();
    await enterCredentials(user);
    expect(await screen.findByText('Set up two-step verification')).toBeInTheDocument();
    expect(screen.getByText('JBSWY3DPEHPK3PXP')).toBeInTheDocument();
    await user.type(screen.getByLabelText('Authenticator code'), '654321');
    await user.click(screen.getByRole('button', { name: 'Finish setup' }));
    expect(onSignedIn).toHaveBeenCalledOnce();
  });

  it('explains a wrong password and clears it', async () => {
    mockApi({ 'POST /auth/login': problem(401, 'INVALID_CREDENTIALS') });
    const { onSignedIn, user } = setup();
    await enterCredentials(user);
    expect(await screen.findByRole('alert')).toHaveTextContent('don’t match');
    expect(screen.getByLabelText('Password')).toHaveValue('');
    expect(onSignedIn).not.toHaveBeenCalled();
  });

  it('keeps the TOTP step on a wrong code, restarts when the MFA step expired', async () => {
    let attempt = 0;
    mockApi({
      'POST /auth/login': { status: 200, body: { stage: 'MFA_VERIFY', mfaToken: 'mfa-1' } },
      'POST /auth/mfa/verify': () =>
        ++attempt === 1 ? problem(401, 'MFA_INVALID') : problem(401, 'MFA_TOKEN_INVALID'),
    });
    const { user } = setup();
    await enterCredentials(user);
    await user.type(await screen.findByLabelText('Authenticator code'), '000000');
    await user.click(screen.getByRole('button', { name: 'Sign in' }));
    expect(await screen.findByRole('alert')).toHaveTextContent('code didn’t match');
    expect(screen.getByLabelText('Authenticator code')).toHaveValue('');

    await user.type(screen.getByLabelText('Authenticator code'), '111111');
    await user.click(screen.getByRole('button', { name: 'Sign in' }));
    expect(await screen.findByRole('alert')).toHaveTextContent('expired');
    expect(screen.getByLabelText('Username')).toBeInTheDocument();
  });

  it('validates before sending anything', async () => {
    const { fetchMock } = mockApi({});
    const { user } = setup();
    await user.click(screen.getByRole('button', { name: 'Continue' }));
    expect(await screen.findByText('Enter your username')).toBeInTheDocument();
    expect(fetchMock).not.toHaveBeenCalled();
  });
});
