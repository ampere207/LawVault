import {
  FileAudio,
  FileImage,
  FileText,
  FileVideo,
  Lock,
  Radio,
  ScrollText,
  File,
  ShieldAlert,
  type LucideIcon,
} from 'lucide-react';
import { cn } from '@/lib/cn';
import type {
  IntegrityState,
  MediaType,
  OrgCode,
  Provenance,
  Sensitivity,
  TimeClaim,
} from '@/lib/domain';
import { HashGlyph } from './HashGlyph';
import { IntegritySeal } from './IntegritySeal';
import { OrgChip } from './OrgChip';
import { ProvenanceBadge } from './ProvenanceBadge';
import { TimeClaimChip } from './TimeClaimChip';

const MEDIA_ICON: Record<MediaType, LucideIcon> = {
  IMAGE: FileImage,
  VIDEO: FileVideo,
  AUDIO: FileAudio,
  DOCUMENT: FileText,
  LOG: ScrollText,
  IOT: Radio,
  OTHER: File,
};

export interface EvidenceSummary {
  code: string;
  title: string;
  mediaType: MediaType;
  sha256: string | null;
  integrity: IntegrityState;
  provenance: Provenance;
  capturedAt: TimeClaim;
  holderOrg: OrgCode;
  sensitivity: Sensitivity;
  /** Server-rendered thumbnail. Never shown for SEALED items. */
  thumbnailUrl?: string;
}

export interface EvidenceCardProps {
  evidence: EvidenceSummary;
  variant?: 'grid' | 'list';
  className?: string;
}

function Thumb({ e, className }: { e: EvidenceSummary; className?: string }) {
  const Icon = MEDIA_ICON[e.mediaType];
  if (e.sensitivity === 'SEALED') {
    return (
      <div
        className={cn(
          'relative flex flex-col items-center justify-center gap-1.5 overflow-hidden bg-bg-sunken text-center hatched',
          className,
        )}
      >
        <Lock aria-hidden className="size-6 text-text-secondary" />
        <span className="px-3 text-caption text-text-secondary">
          Sealed — approval required to view
        </span>
      </div>
    );
  }
  if (e.thumbnailUrl) {
    return (
      <img src={e.thumbnailUrl} alt="" className={cn('object-cover', className)} loading="lazy" />
    );
  }
  return (
    <div
      className={cn(
        'relative flex items-center justify-center overflow-hidden bg-bg-sunken',
        className,
      )}
    >
      <div
        aria-hidden
        className="absolute inset-0 opacity-60 [background:radial-gradient(circle_at_30%_20%,var(--lv-color-bg-overlay),transparent_60%)]"
      />
      <Icon aria-hidden className="relative size-8 text-text-tertiary" />
    </div>
  );
}

/** Evidence summary card (docs/design-system.md#evidencecard). */
export function EvidenceCard({ evidence: e, variant = 'grid', className }: EvidenceCardProps) {
  const restricted = e.sensitivity === 'RESTRICTED';
  const sealed = e.sensitivity === 'SEALED';
  const marker = (sealed || restricted) && (
    <span className="inline-flex items-center gap-1 text-caption font-medium text-text-secondary">
      <ShieldAlert aria-hidden className="size-3.5 text-state-pending" />
      {sealed ? 'Sealed' : 'Restricted'}
    </span>
  );

  if (variant === 'list') {
    return (
      <article
        aria-label={`${e.code} ${e.title}`}
        className={cn(
          'raised flex items-center gap-4 rounded-card border border-line-subtle p-3 hover:border-line-strong',
          className,
        )}
      >
        <Thumb e={e} className="size-14 shrink-0 rounded-input" />
        <IntegritySeal state={e.integrity} size="md" />
        <div className="flex min-w-0 flex-1 flex-col gap-0.5">
          <span className="font-mono text-caption text-text-secondary">{e.code}</span>
          <span className="truncate text-body font-medium">{e.title}</span>
        </div>
        <HashGlyph sha256={e.sha256} size="sm" />
        <ProvenanceBadge provenance={e.provenance} className="hidden xl:inline-flex" />
        <TimeClaimChip claim={e.capturedAt} compact />
        <OrgChip org={e.holderOrg} />
        {marker}
      </article>
    );
  }

  return (
    <article
      aria-label={`${e.code} ${e.title}`}
      className={cn(
        'raised group flex w-72 flex-col overflow-hidden rounded-card border border-line-subtle hover:border-line-strong',
        className,
      )}
    >
      <div className="relative">
        <Thumb e={e} className="aspect-[4/3] w-full" />
        <span className="absolute top-2 left-2 rounded-full bg-bg-base/70 p-1 backdrop-blur-sm">
          <IntegritySeal state={e.integrity} size="md" />
        </span>
        <span className="absolute top-2 right-2">
          <OrgChip org={e.holderOrg} />
        </span>
      </div>
      <div className="flex flex-col gap-3 p-4">
        <div className="flex flex-col gap-0.5">
          <span className="flex items-center justify-between gap-2">
            <span className="font-mono text-caption text-text-secondary">{e.code}</span>
            {marker}
          </span>
          <h3 className="line-clamp-2 text-heading font-semibold">{e.title}</h3>
        </div>
        <HashGlyph sha256={e.sha256} size="sm" />
        <div className="flex flex-wrap gap-1.5">
          <TimeClaimChip claim={e.capturedAt} compact />
          <ProvenanceBadge provenance={e.provenance} />
        </div>
      </div>
    </article>
  );
}
