import type { ReactNode } from 'react';
import { cn } from '@/lib/cn';

/** Fraunces headline + line illustration + one clear action (spec §19.3). */
export function EmptyState({
  title,
  body,
  action,
  className,
}: {
  title: string;
  body: ReactNode;
  action?: ReactNode;
  className?: string;
}) {
  return (
    <div className={cn('flex flex-col items-center gap-4 px-6 py-12 text-center', className)}>
      <svg
        aria-hidden
        width="120"
        height="84"
        viewBox="0 0 120 84"
        fill="none"
        className="text-line-strong"
      >
        <rect x="14" y="10" width="62" height="64" rx="6" stroke="currentColor" strokeWidth="1.5" />
        <path
          d="M24 26h40M24 36h32M24 46h36"
          stroke="currentColor"
          strokeWidth="1.5"
          strokeLinecap="round"
        />
        <circle
          cx="84"
          cy="54"
          r="20"
          className="fill-bg-base stroke-brand-brass"
          strokeWidth="2"
        />
        <circle
          cx="84"
          cy="54"
          r="14"
          stroke="currentColor"
          strokeWidth="1.2"
          strokeDasharray="2 3"
        />
        <path
          d="M77 54l5 5 9-10"
          className="stroke-brand-brass"
          strokeWidth="2.2"
          strokeLinecap="round"
          strokeLinejoin="round"
        />
      </svg>
      <h2 className="font-display text-title text-text-primary">{title}</h2>
      <p className="max-w-md text-body text-text-secondary">{body}</p>
      {action}
    </div>
  );
}
