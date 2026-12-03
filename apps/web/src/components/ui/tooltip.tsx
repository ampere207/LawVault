import { Tooltip as T } from 'radix-ui';
import type { ReactNode } from 'react';

export const TooltipProvider = T.Provider;

export function Tooltip({
  content,
  children,
  side = 'top',
}: {
  content: ReactNode;
  children: ReactNode;
  side?: 'top' | 'bottom' | 'left' | 'right';
}) {
  return (
    <T.Root delayDuration={250}>
      <T.Trigger asChild>{children}</T.Trigger>
      <T.Portal>
        <T.Content
          side={side}
          sideOffset={6}
          className="overlay z-50 max-w-72 rounded-input border border-line-subtle px-3 py-2 text-body-s text-text-primary"
        >
          {content}
          <T.Arrow className="fill-bg-overlay" />
        </T.Content>
      </T.Portal>
    </T.Root>
  );
}
