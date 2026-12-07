import {
  getGetCaseMapQueryKey,
  getListCaseTasksQueryKey,
  useCompleteTask,
  useListCaseTasks,
  useUpdateTask,
  type Task,
} from '@lawvault/api-client-ts';
import { useQueryClient } from '@tanstack/react-query';
import { Link } from '@tanstack/react-router';
import { useState } from 'react';
import { EmptyState } from '@/components/ds/EmptyState';
import { Button } from '@/components/ui/button';
import { errorMessage } from '@/features/auth/errors';
import { TASK_KIND } from '@/features/cases/labels';
import { Loading, ProblemState } from '@/features/cases/states';
import { formatInstant } from '@/lib/format';

const STATUS_STYLE: Record<Task['status'] | 'OVERDUE', string> = {
  OPEN: 'border-brand-brass text-brand-brass',
  OVERDUE: 'border-state-mismatch text-state-mismatch',
  DONE: 'border-state-verified text-state-verified',
  CANCELLED: 'border-line-strong text-text-secondary',
};

export function TasksPanel({ caseId }: { caseId: string }) {
  const list = useListCaseTasks(caseId);
  return (
    <section aria-label="Tasks" className="raised rounded-card border border-line-subtle">
      {list.isPending ? (
        <div className="p-4">
          <Loading label="Loading tasks" rows={3} />
        </div>
      ) : list.isError ? (
        <ProblemState error={list.error} what="tasks" onRetry={() => void list.refetch()} />
      ) : list.data.items.length === 0 ? (
        <EmptyState
          title="No tasks yet"
          body={
            list.data.canManage
              ? 'Use “Drop a task” on the Map tab to place one and assign an officer.'
              : 'Tasks planned for this case appear here.'
          }
        />
      ) : (
        <ul className="divide-y divide-line-subtle">
          {list.data.items.map((t) => (
            <TaskRow key={t.id} t={t} caseId={caseId} />
          ))}
        </ul>
      )}
    </section>
  );
}

function TaskRow({ t, caseId }: { t: Task; caseId: string }) {
  const qc = useQueryClient();
  const update = useUpdateTask();
  const complete = useCompleteTask();
  const [error, setError] = useState<string | null>(null);
  const refresh = () =>
    Promise.all([
      qc.invalidateQueries({ queryKey: getListCaseTasksQueryKey(caseId) }),
      qc.invalidateQueries({ queryKey: getGetCaseMapQueryKey(caseId) }),
    ]);
  const run = (f: () => Promise<unknown>) => {
    setError(null);
    void f()
      .then(refresh)
      .catch((e: unknown) => setError(errorMessage(e)));
  };
  const state = t.overdue ? 'OVERDUE' : t.status;
  return (
    <li className="flex flex-col gap-2 p-4 md:flex-row md:items-start md:justify-between">
      <div className="flex min-w-0 flex-col gap-1">
        <div className="flex flex-wrap items-center gap-2">
          <span className="font-semibold">{t.title}</span>
          {t.kind !== 'GENERAL' && (
            <span className="rounded-input border border-line-strong px-2 py-0.5 text-caption">
              {TASK_KIND[t.kind]}
            </span>
          )}
          <span className={`rounded-input border px-2 py-0.5 text-caption ${STATUS_STYLE[state]}`}>
            {state.toLowerCase()}
          </span>
        </div>
        {t.instructions && <p className="text-body-s">{t.instructions}</p>}
        <p className="text-caption text-text-secondary">
          <span className="font-mono tabular">
            {t.lat.toFixed(5)}, {t.lon.toFixed(5)} · {t.radiusM} m
          </span>{' '}
          · {t.assignee ? t.assignee.name : 'unassigned'}
          {t.dueAt ? ` · due ${formatInstant(t.dueAt)}` : ''}
        </p>
        {t.status === 'DONE' && (
          <p className="text-caption text-text-secondary">
            Done by {t.completedBy?.name ?? 'unknown'}
            {t.completedAt ? ` · ${formatInstant(t.completedAt)}` : ''}
            {t.completionNote ? ` · “${t.completionNote}”` : ''}
          </p>
        )}
        {t.evidence.length > 0 && (
          <p className="flex flex-wrap gap-2 text-caption">
            {t.evidence.map((e) => (
              <Link
                key={e.id}
                to="/evidence/$evidenceId"
                params={{ evidenceId: e.id }}
                className="font-mono hover:underline"
              >
                {e.code}
              </Link>
            ))}
          </p>
        )}
        {error && (
          <p role="alert" className="text-caption text-state-mismatch">
            {error}
          </p>
        )}
      </div>
      <div className="flex shrink-0 gap-2">
        {t.can.complete && (
          <Button
            size="sm"
            disabled={complete.isPending}
            onClick={() => run(() => complete.mutateAsync({ id: t.id, data: {} }))}
          >
            Mark done
          </Button>
        )}
        {t.can.manage && t.status === 'OPEN' && (
          <Button
            size="sm"
            variant="ghost"
            disabled={update.isPending}
            onClick={() =>
              run(() => update.mutateAsync({ id: t.id, data: { status: 'CANCELLED' } }))
            }
          >
            Cancel task
          </Button>
        )}
        {t.can.manage && t.status === 'CANCELLED' && (
          <Button
            size="sm"
            variant="ghost"
            disabled={update.isPending}
            onClick={() => run(() => update.mutateAsync({ id: t.id, data: { status: 'OPEN' } }))}
          >
            Reopen
          </Button>
        )}
      </div>
    </li>
  );
}
