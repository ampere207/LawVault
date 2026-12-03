import type { QueryClient } from '@tanstack/react-query';
import { Outlet, createRootRouteWithContext } from '@tanstack/react-router';
import { EmptyState } from '@/components/ds/EmptyState';

export interface RouterContext {
  queryClient: QueryClient;
}

export const Route = createRootRouteWithContext<RouterContext>()({
  component: () => <Outlet />,
  notFoundComponent: () => (
    <main className="flex min-h-full items-center justify-center">
      <EmptyState
        title="Nothing at this address"
        body="The page you asked for doesn't exist. Check the link, or go back to Home."
      />
    </main>
  ),
});
