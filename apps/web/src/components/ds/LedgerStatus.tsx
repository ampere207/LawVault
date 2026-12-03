import { Blocks, HardDriveDownload } from 'lucide-react';
import { cn } from '@/lib/cn';

export interface LedgerStatusProps {
  /** Recorded on the permissioned ledger. */
  onLedger: boolean;
  className?: string;
}

/**
 * Where an item's record lives. Before the ledger (P1.3) evidence is stored and verified off-chain only — the UI
 * says so instead of implying a blockchain record that does not exist yet.
 */
export function LedgerStatus({ onLedger, className }: LedgerStatusProps) {
  const Icon = onLedger ? Blocks : HardDriveDownload;
  return (
    <span
      className={cn(
        'inline-flex h-6 items-center gap-1.5 rounded-full border px-2 text-caption font-medium',
        onLedger
          ? 'border-state-verified/40 text-text-primary'
          : 'border-line-strong text-text-secondary',
        className,
      )}
    >
      <Icon aria-hidden className="size-3.5" />
      {onLedger ? 'On ledger' : 'Not yet on ledger'}
    </span>
  );
}
