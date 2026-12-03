import { useQueryClient } from '@tanstack/react-query';
import { createFileRoute, redirect, useNavigate } from '@tanstack/react-router';
import { Blocks, Fingerprint, QrCode } from 'lucide-react';
import { motion, useReducedMotion } from 'motion/react';
import type { ReactNode } from 'react';
import { BrandMark } from '@/components/ds/BrandMark';
import { HashGlyph } from '@/components/ds/HashGlyph';
import { IntegritySeal } from '@/components/ds/IntegritySeal';
import { OrgChip } from '@/components/ds/OrgChip';
import { useUi } from '@/app/ui-store';
import { ensureSession, safeRedirect, setSignedIn } from '@/features/auth/session';
import { SignInForm } from '@/features/auth/SignInForm';

export const Route = createFileRoute('/login')({
  validateSearch: (search: Record<string, unknown>): { redirect?: string } =>
    typeof search.redirect === 'string' ? { redirect: search.redirect } : {},
  beforeLoad: async ({ search }) => {
    // Already signed in (e.g. a refresh cookie is still valid): go straight on.
    if ((await ensureSession()) === 'signedIn')
      throw redirect({ to: safeRedirect(search.redirect) });
  },
  component: Login,
});

// Decorative example fingerprint (not the hash of any real file); the UI labels it "Example".
const EXAMPLE_HASH = '5e0f7c4a1b9d28e36f0a4c7b2d91e85f3a6c0b7d4e29f18a5c3b6d0e7f41a29c';

function Point({ icon, title, children }: { icon: ReactNode; title: string; children: ReactNode }) {
  return (
    <li className="flex gap-3.5">
      <span className="mt-0.5 flex size-9 shrink-0 items-center justify-center rounded-input border border-line-strong bg-bg-raised text-brand-brass [&_svg]:size-4">
        {icon}
      </span>
      <span className="flex flex-col gap-0.5">
        <span className="text-body font-semibold text-text-primary">{title}</span>
        <span className="text-body-s text-text-secondary">{children}</span>
      </span>
    </li>
  );
}

function Login() {
  const navigate = useNavigate();
  const queryClient = useQueryClient();
  const { redirect: target } = Route.useSearch();
  const reduce = useReducedMotion();
  const theme = useUi((s) => s.theme);
  const toggleTheme = useUi((s) => s.toggleTheme);

  return (
    <div className="grid min-h-full grid-cols-1 lg:grid-cols-[1.15fr_1fr]">
      {/* Brand panel */}
      <section className="relative hidden overflow-hidden border-r border-line-subtle bg-bg-sunken lg:flex lg:flex-col lg:justify-between lg:p-12 xl:p-16">
        <div
          aria-hidden
          className="pointer-events-none absolute -top-40 -left-40 size-[720px] rounded-full opacity-60 [background:radial-gradient(circle,color-mix(in_srgb,var(--lv-color-brand-brass)_22%,transparent),transparent_65%)]"
        />
        <div
          aria-hidden
          className="pointer-events-none absolute inset-0 opacity-[0.35] [background-image:linear-gradient(var(--lv-color-line-subtle)_1px,transparent_1px),linear-gradient(90deg,var(--lv-color-line-subtle)_1px,transparent_1px)] [background-size:48px_48px] [mask-image:radial-gradient(ellipse_at_30%_40%,black,transparent_75%)]"
        />
        <BrandMark size={32} className="relative" />

        <div className="relative flex flex-col gap-10">
          <div className="flex items-center gap-8">
            <IntegritySeal state="VERIFIED" size="xl" stamp />
            <motion.div
              initial={reduce ? false : { opacity: 0, y: 8 }}
              animate={{ opacity: 1, y: 0 }}
              transition={{ delay: 0.7, duration: 0.32 }}
              className="flex flex-col gap-2"
            >
              <span className="text-caption tracking-wider text-text-secondary uppercase">
                Example fingerprint
              </span>
              <HashGlyph sha256={EXAMPLE_HASH} size="lg" copyable={false} />
            </motion.div>
          </div>
          <h1 className="max-w-xl font-display text-display-xl text-text-primary">
            Evidence, sealed at the source.{' '}
            <span className="text-brand-brass">Custody you can prove.</span>
          </h1>
          <ul className="flex max-w-lg flex-col gap-5">
            <Point icon={<Fingerprint />} title="Hashed and signed at capture">
              SHA-256 on the device, before anything leaves the scene.
            </Point>
            <Point icon={<Blocks />} title="Custody on a permissioned ledger">
              Police, FSL and Court record every hand-off. History is append-only.
            </Point>
            <Point icon={<QrCode />} title="Verifiable by QR, without an account">
              Anyone with the file can re-hash it and compare it with the ledger record.
            </Point>
          </ul>
        </div>

        <p className="relative max-w-xl text-caption text-text-secondary">
          LawVault is an investigation-support system. It preserves records and surfaces leads, but
          cannot by itself prove that evidence was truthful at collection or guarantee legal
          admissibility.
        </p>
      </section>

      {/* Sign-in panel */}
      <section className="flex flex-col items-center justify-center px-6 py-12">
        <div className="flex w-full max-w-sm flex-col gap-8">
          <div className="flex items-center justify-between lg:hidden">
            <BrandMark />
          </div>
          <div className="flex flex-col gap-2">
            <h2 className="font-display text-display-l">Sign in</h2>
            <p className="text-body text-text-secondary">
              Use your department account and authenticator app.
            </p>
          </div>

          <SignInForm
            onSignedIn={(tokens) => {
              queryClient.clear();
              setSignedIn(tokens);
              void navigate({ to: safeRedirect(target) });
            }}
          />

          <div className="flex flex-wrap items-center justify-between gap-3 border-t border-line-subtle pt-5">
            <span className="flex items-center gap-1.5">
              <OrgChip org="POLICE" />
              <OrgChip org="FSL" />
              <OrgChip org="COURT" />
            </span>
            <button
              type="button"
              onClick={toggleTheme}
              className="text-caption text-text-secondary underline-offset-4 hover:text-text-primary hover:underline"
            >
              {theme === 'dark' ? 'Light theme' : 'Dark theme'}
            </button>
          </div>
        </div>
      </section>
    </div>
  );
}
