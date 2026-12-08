import { Navigate, Outlet, createFileRoute, redirect, useLocation } from '@tanstack/react-router';
import { NavRail } from '@/components/layout/NavRail';
import { TopBar } from '@/components/layout/TopBar';
import { ensureSession, useSession } from '@/features/auth/session';
import { CopilotDock } from '@/features/copilot/CopilotDock';

export const Route = createFileRoute('/_app')({
  // Every workspace route needs a session: restore it from the refresh cookie once, otherwise go to sign-in.
  beforeLoad: async ({ location }) => {
    if ((await ensureSession()) !== 'signedIn')
      throw redirect({ to: '/login', search: { redirect: location.href } });
  },
  component: AppLayout,
});

function AppLayout() {
  const status = useSession((s) => s.status);
  const location = useLocation();
  // The session can end while the app is open (refresh failed, signed out elsewhere, sessions revoked).
  if (status === 'signedOut')
    return <Navigate to="/login" search={{ redirect: location.href }} replace />;

  return (
    <div className="flex h-full overflow-hidden">
      <NavRail />
      <div className="flex min-w-0 flex-1 flex-col">
        <TopBar />
        <div className="flex min-h-0 flex-1">
          <main id="main" className="min-w-0 flex-1 overflow-y-auto">
            <div className="mx-auto flex w-full max-w-[1440px] flex-col gap-8 px-8 py-8">
              <Outlet />
            </div>
          </main>
          <CopilotDock />
        </div>
      </div>
    </div>
  );
}
