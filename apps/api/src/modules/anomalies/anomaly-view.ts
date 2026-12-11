import type { Anomaly } from '../../generated/prisma/client';

export interface EvidenceRef {
  id: string;
  code: string;
  title: string;
  mediaType: string;
}

/** API view of one anomaly (tamper screening or insider-threat flag). */
export function anomalyView(r: Anomaly, evidence: EvidenceRef | null, reviewedBy?: string | null) {
  return {
    id: r.id,
    caseId: r.caseId,
    evidence,
    kind: r.kind,
    rule: r.rule,
    score: r.score,
    summary: r.summary,
    details: r.details as Record<string, unknown>,
    limitations: r.limitations,
    engine: r.engine,
    modelVersion: r.modelVersion,
    jobId: r.jobId,
    status: r.status,
    reviewNote: r.reviewNote,
    reviewedBy: reviewedBy ?? null,
    reviewedAt: r.reviewedAt?.toISOString() ?? null,
    createdAt: r.createdAt.toISOString(),
  };
}
