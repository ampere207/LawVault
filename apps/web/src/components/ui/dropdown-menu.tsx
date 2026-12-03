import { DropdownMenu as D } from 'radix-ui';
import type { ComponentProps } from 'react';
import { cn } from '@/lib/cn';

export const DropdownMenu = D.Root;
export const DropdownMenuTrigger = D.Trigger;

export function DropdownMenuContent({ className, ...props }: ComponentProps<typeof D.Content>) {
  return (
    <D.Portal>
      <D.Content
        sideOffset={6}
        className={cn(
          'overlay z-50 min-w-56 rounded-card border border-line-subtle p-1 text-body-s',
          className,
        )}
        {...props}
      />
    </D.Portal>
  );
}

export function DropdownMenuItem({ className, ...props }: ComponentProps<typeof D.Item>) {
  return (
    <D.Item
      className={cn(
        'flex cursor-default items-center gap-2 rounded-input px-2.5 py-2 text-text-primary outline-none',
        'data-[highlighted]:bg-bg-raised data-[disabled]:opacity-45 [&_svg]:size-4 [&_svg]:text-text-secondary',
        className,
      )}
      {...props}
    />
  );
}

export function DropdownMenuLabel({ className, ...props }: ComponentProps<typeof D.Label>) {
  return (
    <D.Label
      className={cn('px-2.5 py-1.5 text-caption text-text-secondary uppercase', className)}
      {...props}
    />
  );
}

export function DropdownMenuSeparator() {
  return <D.Separator className="my-1 h-px bg-line-subtle" />;
}
