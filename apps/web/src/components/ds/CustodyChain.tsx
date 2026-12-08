import { AlertTriangle, CornerDownRight, Unlink } from 'lucide-react';
import { cn } from '@/lib/cn';
import type { OrgCode, TimeClaim } from '@/lib/domain';
import { shortHash } from '@/lib/hash-glyph';
import { OrgChip } from './OrgChip';
import { TimeClaimChip } from './TimeClaimChip';
import { TruthTag } from './TruthTag';

export interface CustodyActor {
  name: string;
  org: OrgCode;
}

export interface CustodyLink {
  kind: 'event';
  id: string;
  /** Ledger event type (spec §8.5), e.g. REGISTERED, TRANSFER_ACCEPTED. */
  type: string;
  actor: CustodyActor;
  at: TimeClaim;
  txId: string;
  summary?: string;
  correction?: { txId: string; reason: string };
}

export interface CustodyGap {
  kind: 'gap';
  id: string;
  /** Human description of the missing span, e.g. "between 14 Mar 15:10 and 15 Mar 09:00". */
  between: string;
}

export type CustodyItem = CustodyLink | CustodyGap;

const EVENT_LABEL: Record<string, string> = {
  REGISTERED: 'Registered',
  TRANSFER_INITIATED: 'Transfer initiated',
  TRANSFER_ACCEPTED: 'Transfer accepted',
  EXAMINATION_STARTED: 'Examination started',
  EXAMINATION_COMPLETED: 'Examination completed',
  INTEGRITY_VERIFIED: 'Integrity verified',
  INTEGRITY_FAILED: 'Integrity check failed',
  RECOVERED_FROM_REPLICA: 'Stored copy restored',
  SUBMITTED_TO_COURT: 'Submitted to court',
  COURT_ACKNOWLEDGED: 'Court acknowledged',
};

const initials = (name: string) =>
  name
    .split(/\s+/)
    .filter((p) => /^[A-Za-z]/.test(p))
    .slice(-2)
    .map((p) => p[0]?.toUpperCase())
    .join('');

const ORG_RING: Record<OrgCode, string> = {
  POLICE: 'ring-org-police',
  FSL: 'ring-org-fsl',
  COURT: 'ring-org-court',
};

/** Chain-of-custody timeline styled as chain links (docs/design-system.md#custodychain). Static in P1.0. */
export function CustodyChain({ items, className }: { items: CustodyItem[]; className?: string }) {
  return (
    <ol aria-label="Chain of custody" className={cn('flex flex-col', className)}>
      {items.map((item, i) => {
        const last = i === items.length - 1;
        return item.kind === 'gap' ? (
          <GapRow key={item.id} gap={item} last={last} />
        ) : (
          <LinkRow key={item.id} link={item} last={last} />
        );
      })}
    </ol>
  );
}

function ChainLinkIcon() {
  return (
    <svg aria-hidden width="22" height="34" viewBox="0 0 22 34" className="shrink-0">
      <rect
        x="3"
        y="2"
        width="16"
        height="30"
        rx="8"
        fill="none"
        className="stroke-brand-brass"
        strokeWidth="3"
      />
      <rect x="8" y="9" width="6" height="16" rx="3" className="fill-bg-base" />
    </svg>
  );
}

function Rail({ broken = false, hidden = false }: { broken?: boolean; hidden?: boolean }) {
  if (hidden) return <span className="flex-1" />;
  return (
    <span
      aria-hidden
      className={cn(
        'mx-auto w-0 flex-1 border-l-2',
        broken ? 'border-dashed border-state-pending' : 'border-line-strong',
      )}
    />
  );
}

function LinkRow({ link, last }: { link: CustodyLink; last: boolean }) {
  return (
    <li className="grid grid-cols-[2.5rem_1fr] gap-x-3">
      <div className="flex flex-col items-center">
        <ChainLinkIcon />
        <Rail hidden={last} />
      </div>
      <div className={cn('flex flex-col gap-2', last ? 'pb-0' : 'pb-5')}>
        <div className="raised flex flex-col gap-2.5 rounded-card border border-line-subtle p-3.5">
          <div className="flex flex-wrap items-center justify-between gap-2">
            <span className="text-body font-semibold">{EVENT_LABEL[link.type] ?? link.type}</span>
            <TruthTag level="observed" />
          </div>
          <div className="flex flex-wrap items-center gap-2">
            <span
              aria-hidden
              className={cn(
                'flex size-7 items-center justify-center rounded-full bg-bg-sunken text-caption font-semibold ring-2',
                ORG_RING[link.actor.org],
              )}
            >
              {initials(link.actor.name)}
            </span>
            <span className="text-body-s text-text-primary">{link.actor.name}</span>
            <OrgChip org={link.actor.org} />
            <TimeClaimChip claim={link.at} />
          </div>
          {link.summary && <p className="text-body-s text-text-secondary">{link.summary}</p>}
          <span
            className="font-mono text-caption text-text-secondary"
            title={`Ledger transaction ${link.txId}`}
          >
            tx {shortHash(link.txId, 8, 6)}
          </span>
        </div>
        {link.correction && (
          <div className="ml-4 flex items-start gap-2 rounded-input border border-line-subtle bg-bg-sunken px-3 py-2 text-body-s text-text-secondary">
            <CornerDownRight aria-hidden className="mt-0.5 size-4 shrink-0" />
            <span>
              Corrected by <span className="font-medium text-text-primary">CORRECTION</span> ·{' '}
              <span className="font-mono text-caption">
                tx {shortHash(link.correction.txId, 8, 6)}
              </span>{' '}
              — {link.correction.reason}. The original record is unchanged.
            </span>
          </div>
        )}
      </div>
    </li>
  );
}

function GapRow({ gap, last }: { gap: CustodyGap; last: boolean }) {
  return (
    <li className="grid grid-cols-[2.5rem_1fr] gap-x-3" aria-label="Custody gap">
      <div className="flex flex-col items-center">
        <Rail broken />
        <Unlink aria-hidden className="my-1 size-5 shrink-0 text-state-pending" />
        <Rail broken hidden={last} />
      </div>
      <div className="pb-5">
        <div className="hatched flex items-start gap-2 rounded-card border border-dashed border-state-pending p-3.5">
          <AlertTriangle aria-hidden className="mt-0.5 size-4 shrink-0 text-state-pending" />
          <div className="flex flex-col gap-0.5">
            <span className="text-body font-semibold">Custody gap</span>
            <span className="text-body-s text-text-secondary">
              No ledger record {gap.between}. Shown as missing — not inferred.
            </span>
          </div>
        </div>
      </div>
    </li>
  );
}
