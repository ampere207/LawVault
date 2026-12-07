import {
  useGetCaseCompliance,
  type ComplianceResult,
  type ComplianceReport,
} from '@lawvault/api-client-ts';
import { Link } from '@tanstack/react-router';
import { CircleCheck, CircleHelp, OctagonX, RefreshCw, TriangleAlert, Info } from 'lucide-react';
import { Button } from '@/components/ui/button';
import { Loading, ProblemState } from '@/features/cases/states';
import { cn } from '@/lib/cn';
import { formatInstant } from '@/lib/format';

const FLAG_STYLE: Record<
  ComplianceResult['severity'],
  { label: string; icon: typeof Info; tone: string }
> = {
  BLOCKER: { label: 'Blocker', icon: OctagonX, tone: 'border-state-mismatch text-state-mismatch' },
  WARN: { label: 'Warning', icon: TriangleAlert, tone: 'border-state-pending text-state-pending' },
  INFO: { label: 'Info', icon: Info, tone: 'border-line-strong text-text-secondary' },
};

/** Procedural compliance checker for a case (spec §14.4): flags for a person to act on, never a legal verdict. */
export function CompliancePanel({ caseId }: { caseId: string }) {
  const q = useGetCaseCompliance(caseId);
  if (q.isPending) return <Loading label="Checking compliance rules" />;
  if (q.isError)
    return (
      <section className="raised rounded-card border border-line-subtle">
        <ProblemState
          error={q.error}
          what="the compliance check"
          onRetry={() => void q.refetch()}
        />
      </section>
    );
  return <Report r={q.data} refreshing={q.isFetching} onRefresh={() => void q.refetch()} />;
}

function Report({
  r,
  refreshing,
  onRefresh,
}: {
  r: ComplianceReport;
  refreshing: boolean;
  onRefresh: () => void;
}) {
  const open = r.results.filter((x) => x.status !== 'PASS');
  const passed = r.results.filter((x) => x.status === 'PASS');
  return (
    <section
      aria-label="Compliance"
      className="raised flex flex-col rounded-card border border-line-subtle"
    >
      <header className="flex flex-col gap-3 border-b border-line-subtle p-4 md:flex-row md:items-center md:justify-between">
        <dl className="flex flex-wrap gap-x-6 gap-y-2 text-body-s">
          <Count label="Blockers" n={r.summary.blockers} tone="text-state-mismatch" />
          <Count label="Warnings" n={r.summary.warnings} tone="text-state-pending" />
          <Count label="Info" n={r.summary.info} />
          <Count label="Needs a person" n={r.summary.notEvaluated} />
          <Count label="Passed" n={r.summary.passed} tone="text-state-verified" />
        </dl>
        <div className="flex items-center gap-3 text-caption text-text-secondary">
          <span>
            Rule set <span className="font-mono">{r.ruleSet}</span> · {formatInstant(r.evaluatedAt)}
          </span>
          <Button variant="secondary" size="sm" disabled={refreshing} onClick={onRefresh}>
            <RefreshCw
              aria-hidden
              className={cn(refreshing && 'animate-spin motion-reduce:animate-none')}
            />
            Re-check
          </Button>
        </div>
      </header>
      <p className="border-b border-line-subtle p-4 text-body-s text-text-secondary">{r.notice}</p>
      <ul className="divide-y divide-line-subtle">
        {open.map((x) => (
          <RuleRow key={x.ruleId} x={x} />
        ))}
      </ul>
      {passed.length > 0 && (
        <details className="border-t border-line-subtle">
          <summary className="cursor-pointer p-4 text-body-s text-text-secondary">
            {passed.length} rule{passed.length === 1 ? '' : 's'} passed
          </summary>
          <ul className="divide-y divide-line-subtle">
            {passed.map((x) => (
              <RuleRow key={x.ruleId} x={x} />
            ))}
          </ul>
        </details>
      )}
    </section>
  );
}

function Count({ label, n, tone }: { label: string; n: number; tone?: string }) {
  return (
    <div className="flex flex-col">
      <dt className="text-caption text-text-secondary">{label}</dt>
      <dd className={cn('font-mono text-title tabular', n > 0 && tone)}>{n}</dd>
    </div>
  );
}

function Status({ x }: { x: ComplianceResult }) {
  if (x.status === 'PASS')
    return (
      <span className="inline-flex items-center gap-1 text-caption text-state-verified">
        <CircleCheck aria-hidden className="size-4" /> Passed
      </span>
    );
  if (x.status === 'NOT_EVALUATED')
    return (
      <span className="hatched inline-flex items-center gap-1 rounded-input border border-dashed border-line-strong px-2 py-0.5 text-caption text-text-secondary">
        <CircleHelp aria-hidden className="size-4" /> Needs a person to decide
      </span>
    );
  const s = FLAG_STYLE[x.severity];
  return (
    <span
      className={cn(
        'inline-flex items-center gap-1 rounded-input border px-2 py-0.5 text-caption font-medium',
        s.tone,
      )}
    >
      <s.icon aria-hidden className="size-4" /> {s.label}
    </span>
  );
}

function RuleRow({ x }: { x: ComplianceResult }) {
  return (
    <li className="flex flex-col gap-2 p-4">
      <div className="flex flex-wrap items-center gap-2">
        <Status x={x} />
        <span className="font-semibold">{x.title}</span>
        <span className="font-mono text-caption text-text-secondary">{x.ruleId}</span>
        {x.legalRef && (
          <span className="text-caption text-text-secondary">
            {x.legalRef.citation}
            {x.legalRef.inCorpus ? (
              <>
                {' '}
                — {x.legalRef.title} <span className="opacity-80">({x.legalRef.sourceKey})</span>
              </>
            ) : (
              ' — not in the loaded legal corpus'
            )}
          </span>
        )}
        {!x.verifiedByCounsel && (
          <span className="text-caption text-text-secondary">· rule not reviewed by counsel</span>
        )}
      </div>
      {x.status !== 'PASS' && (
        <>
          <p className="text-body-s">{x.message}</p>
          {x.findings.length > 0 && (
            <ul className="flex flex-col gap-1 border-l-2 border-line-strong pl-3 text-body-s">
              {x.findings.map((f, i) => (
                <li key={i}>
                  {f.evidenceIds.length === 1 && f.taskIds.length === 0 ? (
                    <Link
                      to="/evidence/$evidenceId"
                      params={{ evidenceId: f.evidenceIds[0] ?? '' }}
                      className="underline decoration-line-strong underline-offset-2 hover:text-brand-brass"
                    >
                      {f.detail}
                    </Link>
                  ) : (
                    f.detail
                  )}
                </li>
              ))}
            </ul>
          )}
          <p className="text-caption text-text-secondary">
            <span className="font-medium text-text-primary">What to do:</span> {x.remediation}
          </p>
        </>
      )}
    </li>
  );
}
