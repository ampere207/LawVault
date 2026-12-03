import { cn } from '@/lib/cn';

/** LawVault seal mark + wordmark. */
export function BrandMark({
  withWordmark = true,
  size = 28,
  className,
}: {
  withWordmark?: boolean;
  size?: number;
  className?: string;
}) {
  return (
    <span className={cn('inline-flex items-center gap-2.5', className)}>
      <svg aria-hidden width={size} height={size} viewBox="0 0 64 64">
        <circle
          cx="32"
          cy="32"
          r="29"
          className="fill-bg-raised stroke-brand-brass"
          strokeWidth="4"
        />
        <circle
          cx="32"
          cy="32"
          r="21"
          fill="none"
          className="stroke-brand-brass"
          strokeWidth="1.4"
          strokeDasharray="2 3"
        />
        <path
          d="M22 33l7 7 14-16"
          fill="none"
          className="stroke-state-verified"
          strokeWidth="5"
          strokeLinecap="round"
          strokeLinejoin="round"
        />
      </svg>
      {withWordmark && (
        <span className="font-display text-heading font-semibold tracking-tight text-text-primary">
          LawVault
        </span>
      )}
    </span>
  );
}
