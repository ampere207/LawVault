import {
  useAuthLogin,
  useAuthMfaEnroll,
  useAuthMfaVerify,
  type MfaEnrollResponse,
  type TokenResponse,
} from '@lawvault/api-client-ts';
import { AuthLoginBody } from '@lawvault/api-client-ts/zod';
import { zodResolver } from '@hookform/resolvers/zod';
import { KeyRound, TriangleAlert } from 'lucide-react';
import QRCode from 'qrcode';
import { useEffect, useState } from 'react';
import { useForm } from 'react-hook-form';
import { z } from 'zod';
import { Button } from '@/components/ui/button';
import { Input, Label } from '@/components/ui/input';
import { errorMessage, restartsSignIn } from './errors';

type Step =
  | { kind: 'credentials' }
  | { kind: 'verify'; mfaToken: string }
  | { kind: 'enroll'; mfaToken: string; enrollment: MfaEnrollResponse };

const CodeForm = z.object({ code: z.string().regex(/^\d{6}$/, 'Enter the 6-digit code') });

function FormError({ message }: { message: string | null }) {
  if (!message) return null;
  return (
    <p
      role="alert"
      className="flex gap-2 rounded-input border border-state-mismatch px-3 py-2 text-body-s text-text-primary"
    >
      <TriangleAlert aria-hidden className="mt-0.5 size-4 shrink-0 text-state-mismatch" />
      {message}
    </p>
  );
}

function FieldError({ id, message }: { id: string; message?: string }) {
  return message ? (
    <span id={id} className="text-caption text-state-mismatch">
      {message}
    </span>
  ) : null;
}

/**
 * Password step → TOTP (enrol on first sign-in) → tokens. Every step is a real server round trip; nothing is
 * assumed to succeed early (spec §11.2).
 */
export function SignInForm({ onSignedIn }: { onSignedIn: (t: TokenResponse) => void }) {
  const [step, setStep] = useState<Step>({ kind: 'credentials' });
  const [error, setError] = useState<string | null>(null);

  const login = useAuthLogin();
  const enroll = useAuthMfaEnroll();
  const verify = useAuthMfaVerify();

  const creds = useForm<z.infer<typeof AuthLoginBody>>({
    resolver: zodResolver(AuthLoginBody),
    defaultValues: { username: '', password: '' },
  });
  const codeForm = useForm<z.infer<typeof CodeForm>>({
    resolver: zodResolver(CodeForm),
    defaultValues: { code: '' },
  });

  const restart = (message: string) => {
    setStep({ kind: 'credentials' });
    codeForm.reset();
    creds.resetField('password');
    setError(message);
  };

  const submitCredentials = creds.handleSubmit(async (body) => {
    setError(null);
    try {
      const r = await login.mutateAsync({ data: body });
      if (r.stage === 'MFA_VERIFY') {
        setStep({ kind: 'verify', mfaToken: r.mfaToken });
        return;
      }
      const enrollment = await enroll.mutateAsync({ data: { mfaToken: r.mfaToken } });
      setStep({ kind: 'enroll', mfaToken: r.mfaToken, enrollment });
    } catch (e) {
      creds.resetField('password');
      setError(errorMessage(e));
    }
  });

  const submitCode = codeForm.handleSubmit(async ({ code }) => {
    if (step.kind === 'credentials') return;
    setError(null);
    try {
      const tokens = await verify.mutateAsync({ data: { mfaToken: step.mfaToken, code } });
      onSignedIn(tokens);
    } catch (e) {
      if (restartsSignIn(e)) restart(errorMessage(e));
      else {
        codeForm.reset();
        setError(errorMessage(e));
      }
    }
  });

  if (step.kind === 'credentials') {
    const busy = login.isPending || enroll.isPending;
    return (
      <form className="flex flex-col gap-5" onSubmit={(e) => void submitCredentials(e)} noValidate>
        <FormError message={error} />
        <div className="flex flex-col gap-1.5">
          <Label htmlFor="username">Username</Label>
          <Input
            id="username"
            autoComplete="username"
            placeholder="meera.investigator"
            aria-invalid={!!creds.formState.errors.username}
            aria-describedby={creds.formState.errors.username ? 'username-error' : undefined}
            {...creds.register('username')}
          />
          <FieldError
            id="username-error"
            message={creds.formState.errors.username && 'Enter your username'}
          />
        </div>
        <div className="flex flex-col gap-1.5">
          <Label htmlFor="password">Password</Label>
          <Input
            id="password"
            type="password"
            autoComplete="current-password"
            placeholder="••••••••••"
            aria-invalid={!!creds.formState.errors.password}
            aria-describedby={creds.formState.errors.password ? 'password-error' : undefined}
            {...creds.register('password')}
          />
          <FieldError
            id="password-error"
            message={creds.formState.errors.password && 'Enter your password'}
          />
        </div>
        <Button type="submit" size="lg" className="mt-1 w-full" disabled={busy}>
          {busy ? 'Checking…' : 'Continue'}
        </Button>
      </form>
    );
  }

  return (
    <form className="flex flex-col gap-5" onSubmit={(e) => void submitCode(e)} noValidate>
      {step.kind === 'enroll' && <EnrollPanel enrollment={step.enrollment} />}
      <FormError message={error} />
      <div className="flex flex-col gap-1.5">
        <Label htmlFor="otp" className="flex items-center gap-1.5">
          <KeyRound aria-hidden className="size-3.5" /> Authenticator code
        </Label>
        <Input
          id="otp"
          inputMode="numeric"
          autoComplete="one-time-code"
          // Room for a pasted "123 456"; spaces and dashes are stripped before sending.
          maxLength={9}
          placeholder="000000"
          // eslint-disable-next-line jsx-a11y/no-autofocus -- the only field on this step
          autoFocus
          aria-invalid={!!codeForm.formState.errors.code}
          aria-describedby={codeForm.formState.errors.code ? 'otp-error' : undefined}
          className="text-center font-mono text-title tracking-[0.5em]"
          {...codeForm.register('code', {
            setValueAs: (v: string) => v.replace(/\D/g, '').slice(0, 6),
          })}
        />
        <FieldError id="otp-error" message={codeForm.formState.errors.code?.message} />
      </div>
      <Button type="submit" size="lg" className="w-full" disabled={verify.isPending}>
        {verify.isPending ? 'Verifying…' : step.kind === 'enroll' ? 'Finish setup' : 'Sign in'}
      </Button>
      <button
        type="button"
        onClick={() => restart('')}
        className="self-start text-caption text-text-secondary underline-offset-4 hover:text-text-primary hover:underline"
      >
        Use a different account
      </button>
    </form>
  );
}

function EnrollPanel({ enrollment }: { enrollment: MfaEnrollResponse }) {
  const [qr, setQr] = useState<string | null>(null);
  useEffect(() => {
    let live = true;
    QRCode.toDataURL(enrollment.otpauthUri, { margin: 1, width: 200 })
      .then((url) => live && setQr(url))
      .catch(() => live && setQr(null));
    return () => {
      live = false;
    };
  }, [enrollment.otpauthUri]);

  return (
    <div className="flex flex-col gap-4 rounded-card border border-line-subtle bg-bg-sunken p-4">
      <div className="flex flex-col gap-1">
        <span className="text-body font-semibold text-text-primary">
          Set up two-step verification
        </span>
        <span className="text-body-s text-text-secondary">
          Scan this code with your authenticator app, then enter the 6-digit code it shows.
        </span>
      </div>
      <div className="flex justify-center">
        {qr ? (
          <img
            src={qr}
            alt={`QR code for ${enrollment.issuer} (${enrollment.account})`}
            width={200}
            height={200}
            className="rounded-input bg-white p-1"
          />
        ) : (
          <div aria-hidden className="size-[200px] animate-pulse rounded-input bg-bg-overlay" />
        )}
      </div>
      <div className="flex flex-col gap-1">
        <span className="text-caption text-text-secondary">
          Can’t scan? Enter this key instead:
        </span>
        <code className="font-mono text-body-s break-all text-text-primary select-all">
          {enrollment.secret}
        </code>
      </div>
    </div>
  );
}
