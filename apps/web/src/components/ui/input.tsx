import type { ComponentProps } from 'react';
import { cn } from '@/lib/cn';

export function Input({ className, ...props }: ComponentProps<'input'>) {
  return (
    <input
      className={cn(
        'h-11 w-full rounded-input border border-line-strong bg-bg-sunken px-3 text-body text-text-primary',
        'placeholder:text-text-secondary placeholder:opacity-80 transition-colors duration-(--lv-duration-micro)',
        'hover:border-text-tertiary focus-visible:border-brand-brass focus-visible:outline-none',
        'focus-visible:ring-2 focus-visible:ring-brand-brass/40 aria-invalid:border-state-mismatch',
        className,
      )}
      {...props}
    />
  );
}

export function Label({ className, ...props }: ComponentProps<'label'>) {
  // htmlFor is passed through props; call sites are checked by jsx-a11y via labelComponents.
  return (
    // eslint-disable-next-line jsx-a11y/label-has-associated-control
    <label className={cn('text-body-s font-medium text-text-secondary', className)} {...props} />
  );
}
