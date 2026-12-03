import { Blocks } from 'lucide-react';
import { cn } from '@/lib/cn';
import type { OrgCode } from '@/lib/domain';
import { OrgChip } from './OrgChip';

export interface LedgerReceiptProps {
  /** Fabric transaction id. */
  txId: string;
  /** Block number as a decimal string; null when not known (e.g. a replayed receipt). */
  blockNumber: string | null;
  /** Organisation whose identity submitted the transaction. */
  org: OrgCode;
  /** What the transaction recorded, e.g. "Transfer accepted". */
  label: string;
  className?: string;
}

/**
 * Compact proof that a step is on the permissioned ledger (docs/design-system.md#ledgerreceipt). Public anchoring
 * arrives later (P3.6), so the card says the receipt is not anchored rather than implying it is.
 */
export function LedgerReceipt({ txId, blockNumber, org, label, className }: LedgerReceiptProps) {
  return (
    <figure
      aria-label={`Ledger receipt: ${label}`}
      className={cn(
        'flex flex-col gap-2 rounded-input border border-line-subtle bg-bg-sunken p-3',
        className,
      )}
    >
      <figcaption className="flex items-center gap-2 text-body-s font-medium">
        <Blocks aria-hidden className="size-4 text-state-verified" />
        Ledger receipt · {label}
      </figcaption>
      <dl className="grid grid-cols-[auto_1fr] gap-x-3 gap-y-1 text-caption">
        <dt className="text-text-secondary">Transaction</dt>
        <dd className="truncate font-mono text-text-primary" title={txId}>
          {txId}
        </dd>
        <dt className="text-text-secondary">Block</dt>
        <dd className="font-mono text-text-primary">{blockNumber ?? 'not reported'}</dd>
        <dt className="text-text-secondary">Submitted by</dt>
        <dd>
          <OrgChip org={org} />
        </dd>
        <dt className="text-text-secondary">Public anchor</dt>
        <dd className="text-text-secondary">Not anchored yet</dd>
      </dl>
    </figure>
  );
}
