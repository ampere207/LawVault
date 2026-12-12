import {
  Blocks,
  Camera,
  Globe,
  PenLine,
  Server,
  Smartphone,
  Stamp,
  type LucideIcon,
} from 'lucide-react';
import { cn } from '@/lib/cn';
import type { TimeClaim, TimeSource } from '@/lib/domain';
import { formatInstant, formatUncertainty } from '@/lib/format';
import { Tooltip } from '@/components/ui/tooltip';

export const TIME_SOURCE: Record<TimeSource, { label: string; icon: LucideIcon; trust: string }> = {
  DEVICE: {
    label: 'Device',
    icon: Smartphone,
    trust:
      'Device clock: a claim made by the capturing phone, not proof. It may be wrong or altered.',
  },
  SERVER: {
    label: 'Server',
    icon: Server,
    trust: 'LawVault server clock when the item was received.',
  },
  TSA: {
    label: 'TSA',
    icon: Stamp,
    trust:
      'RFC 3161 trusted timestamp: shows the hash existed at this time, independent of the device clock.',
  },
  LEDGER: {
    label: 'Ledger',
    icon: Blocks,
    trust: 'Fabric transaction timestamp: when the ledger recorded this event.',
  },
  EXIF: {
    label: 'EXIF',
    icon: Camera,
    trust: 'Embedded file metadata: easy to edit, so treat it as a claim.',
  },
  MANUAL: { label: 'Manual', icon: PenLine, trust: 'Entered by a person.' },
  EXTERNAL: {
    label: 'External',
    icon: Globe,
    trust: 'From an external system (for example a CCTV recorder clock): a claim.',
  },
};

export interface TimeClaimChipProps {
  claim: TimeClaim;
  compact?: boolean;
  className?: string;
}

/** Time + source + uncertainty (docs/design-system.md#timeclaimchip). */
export function TimeClaimChip({ claim, compact = false, className }: TimeClaimChipProps) {
  const src = TIME_SOURCE[claim.source];
  const Icon = src.icon;
  const base =
    'inline-flex h-7 items-center gap-1.5 rounded-full border px-2.5 text-body-s tabular whitespace-nowrap';

  if (!claim.value) {
    return (
      <span
        className={cn(
          base,
          'hatched border-dashed border-line-strong text-text-secondary',
          className,
        )}
      >
        <Icon aria-hidden className="size-3.5" />
        Time — missing
      </span>
    );
  }

  const unc = formatUncertainty(claim.uncertaintySec);
  return (
    <Tooltip
      content={
        <span className="flex flex-col gap-1">
          <span className="font-medium">{formatInstant(claim.value)}</span>
          <span className="text-text-secondary">{src.trust}</span>
          {unc && <span className="text-text-secondary">Uncertainty {unc}</span>}
          {claim.note && <span className="text-text-secondary">{claim.note}</span>}
        </span>
      }
    >
      <button
        type="button"
        className={cn(
          base,
          'relative cursor-help border-line-strong bg-bg-sunken text-text-primary hover:border-text-tertiary',
          className,
        )}
      >
        <Icon aria-hidden className="size-3.5 text-text-secondary" />
        <span>{formatInstant(claim.value, { compact })}</span>
        {compact && <span className="sr-only">{formatInstant(claim.value)}</span>}
        <span className="text-text-secondary">· {src.label}</span>
        {unc && <span className="font-mono text-caption text-text-secondary">{unc}</span>}
      </button>
    </Tooltip>
  );
}
