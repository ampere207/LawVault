import {
  BadgeCheck,
  Blocks,
  CircleSlash,
  HelpCircle,
  Sparkles,
  type LucideIcon,
} from 'lucide-react';
import { cn } from '@/lib/cn';
import type { TruthLevel } from '@/lib/domain';

const STYLE: Record<TruthLevel, { label: string; icon: LucideIcon; className: string }> = {
  observed: {
    label: 'Observed',
    icon: Blocks,
    className: 'border border-truth-observed/70 text-text-primary',
  },
  suggested: {
    label: 'Suggested',
    icon: Sparkles,
    className:
      'border border-dashed border-truth-suggested text-text-primary [&_svg]:text-truth-suggested',
  },
  confirmed: {
    label: 'Confirmed',
    icon: BadgeCheck,
    className:
      'border-[3px] border-double border-truth-confirmed text-text-primary [&_svg]:text-truth-confirmed',
  },
  rejected: {
    label: 'Rejected',
    icon: CircleSlash,
    className: 'border border-line-strong text-text-secondary line-through opacity-80',
  },
  missing: {
    label: 'Missing',
    icon: HelpCircle,
    className: 'hatched border border-dashed border-line-strong text-text-secondary',
  },
};

/** Truth-level marker (spec §19.4): observed fact vs algorithmic suggestion vs human-confirmed. */
export function TruthTag({
  level,
  label,
  className,
}: {
  level: TruthLevel;
  label?: string;
  className?: string;
}) {
  const s = STYLE[level];
  const Icon = s.icon;
  return (
    <span
      className={cn(
        'inline-flex h-6 items-center gap-1 rounded-full px-2 text-caption font-medium',
        s.className,
        className,
      )}
      data-truth={level}
    >
      <Icon aria-hidden className="size-3.5" />
      {label ?? s.label}
    </span>
  );
}
