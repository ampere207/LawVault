import { QueryClient } from '@tanstack/react-query';

// Server state only via TanStack Query + generated hooks (spec §19.10). No fetching in useEffect.
export const queryClient = new QueryClient({
  defaultOptions: {
    queries: { staleTime: 30_000, retry: 1, refetchOnWindowFocus: false },
    mutations: { retry: 0 },
  },
});
