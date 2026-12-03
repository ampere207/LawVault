import type { ReactNode } from 'react';

export function PageHeader({
  eyebrow,
  title,
  children,
}: {
  eyebrow?: string;
  title: string;
  children?: ReactNode;
}) {
  return (
    <div className="flex flex-col gap-1.5">
      {eyebrow && (
        <span className="text-caption font-medium tracking-wider text-brand-brass uppercase">
          {eyebrow}
        </span>
      )}
      <h1 className="font-display text-display-l text-text-primary">{title}</h1>
      {children && <p className="max-w-2xl text-body text-text-secondary">{children}</p>}
    </div>
  );
}
