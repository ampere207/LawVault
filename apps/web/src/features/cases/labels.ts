import type {
  CaseRole,
  CaseStatus,
  EvidenceSource,
  EvidenceStatus,
  EvidenceSummary as ApiEvidenceSummary,
  Sensitivity,
  TaskKind,
} from '@lawvault/api-client-ts';
import type { EvidenceSummary as CardSummary } from '@/components/ds/EvidenceCard';
import type { Provenance } from '@/lib/domain';

export const TASK_KIND: Record<TaskKind, string> = {
  GENERAL: 'General',
  SEARCH_SEIZURE: 'Search & seizure',
  SCENE_VISIT: 'Scene visit',
};

export const CASE_STATUS: Record<CaseStatus, string> = {
  OPEN: 'Open',
  UNDER_INVESTIGATION: 'Under investigation',
  CHARGESHEETED: 'Charge-sheeted',
  CLOSED: 'Closed',
  ARCHIVED: 'Archived',
};

export const CASE_ROLE: Record<CaseRole, string> = {
  LEAD: 'Lead',
  MEMBER: 'Member',
  ANALYST: 'Analyst',
  REVIEWER: 'Reviewer',
};

export const SENSITIVITY: Record<Sensitivity, string> = {
  NORMAL: 'Normal',
  RESTRICTED: 'Restricted',
  SEALED: 'Sealed',
};

export const EVIDENCE_STATUS: Record<EvidenceStatus, string> = {
  RECEIVED: 'Stored and verified',
  VERIFYING: 'Verifying',
  REGISTERED: 'Registered',
  REJECTED: 'Rejected',
  IN_CUSTODY: 'In custody',
  TRANSFER_PENDING: 'Transfer pending',
  UNDER_EXAMINATION: 'Under examination',
  SUBMITTED_TO_COURT: 'Submitted to court',
  DISPOSAL_PENDING: 'Disposal pending',
  DISPOSED: 'Disposed',
};

function provenance(source: EvidenceSource): Provenance {
  switch (source) {
    case 'WEB_UPLOAD':
      return { kind: 'WEB_UPLOAD' };
    case 'IMPORTED':
      return { kind: 'IMPORTED' };
    case 'DERIVED':
      return { kind: 'DERIVED', fromCode: 'parent item' };
    case 'DEVICE_SIGNED':
      // Key security level arrives with device registration (P2.1); claim the weakest until then.
      return { kind: 'DEVICE_SIGNED', securityLevel: 'SOFTWARE' };
  }
}

/** API evidence → EvidenceCard props. Lists carry the server receipt time; capture time lives on the detail page. */
export function toCard(e: ApiEvidenceSummary): CardSummary {
  return {
    code: e.code,
    title: e.title,
    mediaType: e.mediaType,
    sha256: e.sha256,
    integrity: e.integrity,
    provenance: provenance(e.source),
    capturedAt: { value: e.createdAt, source: 'SERVER', note: 'Received by LawVault' },
    holderOrg: e.holderOrg ?? e.uploadedBy.org,
    sensitivity: e.sensitivity,
  };
}
