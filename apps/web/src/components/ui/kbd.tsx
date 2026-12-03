import type { ReactNode } from 'react';

export function Kbd({ children }: { children: ReactNode }) {
  return (
    <kbd className="rounded-input border border-line-strong bg-bg-sunken px-1.5 py-0.5 font-mono text-caption text-text-secondary">
      {children}
    </kbd>
  );
}
