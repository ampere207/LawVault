import { Download, GitBranch, ShieldCheck, Upload } from 'lucide-react';
import { cn } from '@/lib/cn';
import type { Provenance, SecurityLevel } from '@/lib/domain';

const LEVEL: Record<SecurityLevel, string> = {
  STRONGBOX: 'StrongBox',
  TEE: 'TEE',
  SECURE_ENCLAVE: 'Secure Enclave',
  SOFTWARE: 'Software key',
};

export function provenanceText(p: Provenance): string {
  switch (p.kind) {
    case 'DEVICE_SIGNED':
      return `Device-signed · ${LEVEL[p.securityLevel]}`;
    case 'WEB_UPLOAD':
      return 'Web upload · server-attested';
    case 'DERIVED':
      return `Derived from ${p.fromCode}`;
    case 'IMPORTED':
      return 'Imported';
  }
}

const ICON = {
  DEVICE_SIGNED: ShieldCheck,
  WEB_UPLOAD: Upload,
  DERIVED: GitBranch,
  IMPORTED: Download,
} as const;

/** How the item entered LawVault (docs/design-system.md#provenancebadge). */
export function ProvenanceBadge({
  provenance,
  className,
}: {
  provenance: Provenance;
  className?: string;
}) {
  const Icon = ICON[provenance.kind];
  return (
    <span
      className={cn(
        'inline-flex h-7 items-center gap-1.5 rounded-full border border-line-strong px-2.5 text-body-s text-text-secondary whitespace-nowrap',
        className,
      )}
    >
      <Icon aria-hidden className="size-3.5" />
      <span className={provenance.kind === 'DERIVED' ? 'font-mono text-caption' : undefined}>
        {provenanceText(provenance)}
      </span>
    </span>
  );
}
