import { ApiError } from '@lawvault/api-client-ts';
import { EmptyState } from '@/components/ds/EmptyState';
import { Button } from '@/components/ui/button';
import { errorMessage } from '@/features/auth/errors';

/** Loading skeleton rows. */
export function Loading({ label, rows = 4 }: { label: string; rows?: number }) {
  return (
    <div role="status" aria-busy="true" aria-label={label} className="flex flex-col gap-3 p-4">
      {Array.from({ length: rows }, (_, i) => (
        <div key={i} className="h-10 animate-pulse rounded-input bg-bg-overlay" />
      ))}
    </div>
  );
}

/**
 * The failure states every screen needs (CLAUDE.md §5): offline, permission denied, not found, other errors.
 * `what` names the thing in plain words ("this case").
 */
export function ProblemState({
  error,
  what,
  onRetry,
}: {
  error: unknown;
  what: string;
  onRetry?: () => void;
}) {
  const retry = onRetry && (
    <Button variant="secondary" onClick={onRetry}>
      Try again
    </Button>
  );
  if (error instanceof TypeError)
    return <EmptyState title="You’re offline" body="Reconnect and try again." action={retry} />;
  if (error instanceof ApiError && error.status === 403)
    return (
      <EmptyState
        title="You don’t have access"
        body={`Your role does not allow you to open ${what}. Ask the case lead or your supervisor if you need access.`}
      />
    );
  if (error instanceof ApiError && error.status === 404)
    return (
      <EmptyState
        title="Not found"
        body={`We couldn’t find ${what}. It may have been moved or never existed.`}
      />
    );
  return <EmptyState title={`Couldn’t load ${what}`} body={errorMessage(error)} action={retry} />;
}
