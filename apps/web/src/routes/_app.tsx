import { Outlet, createFileRoute } from '@tanstack/react-router';
import { NavRail } from '@/components/layout/NavRail';
import { TopBar } from '@/components/layout/TopBar';

export const Route = createFileRoute('/_app')({
  // P1.1: redirect to /login when there is no session, and gate routes by role.
  beforeLoad: () => undefined,
  component: AppLayout,
});

function AppLayout() {
  return (
    <div className="flex h-full overflow-hidden">
      <NavRail />
      <div className="flex min-w-0 flex-1 flex-col">
        <TopBar />
        <main id="main" className="flex-1 overflow-y-auto">
          <div className="mx-auto flex w-full max-w-[1440px] flex-col gap-8 px-8 py-8">
            <Outlet />
          </div>
        </main>
      </div>
    </div>
  );
}
