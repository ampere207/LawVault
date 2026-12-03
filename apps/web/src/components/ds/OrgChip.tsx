import { cn } from '@/lib/cn';
import type { OrgCode } from '@/lib/domain';

const ORG: Record<OrgCode, { label: string; dot: string }> = {
  POLICE: { label: 'Police', dot: 'bg-org-police' },
  FSL: { label: 'FSL', dot: 'bg-org-fsl' },
  COURT: { label: 'Court', dot: 'bg-org-court' },
};

export function OrgChip({ org, className }: { org: OrgCode; className?: string }) {
  const o = ORG[org];
  return (
    <span
      className={cn(
        'inline-flex h-6 items-center gap-1.5 rounded-full bg-bg-sunken px-2 text-caption font-medium text-text-primary',
        className,
      )}
    >
      <span aria-hidden className={cn('size-2 rounded-full', o.dot)} />
      {o.label}
    </span>
  );
}
