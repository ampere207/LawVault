import {
  getGetEvidenceQueryKey,
  useCheckEvidenceTsa,
  useGetEvidence,
  useVerifyEvidence,
  type EvidenceDetail,
} from '@lawvault/api-client-ts';
import { useQueryClient } from '@tanstack/react-query';
import { createFileRoute, Link } from '@tanstack/react-router';
import { ShieldCheck } from 'lucide-react';
import { useState } from 'react';
import { HashGlyph } from '@/components/ds/HashGlyph';
import { IntegritySeal } from '@/components/ds/IntegritySeal';
import { LedgerStatus } from '@/components/ds/LedgerStatus';
import { OrgChip } from '@/components/ds/OrgChip';
import { ProvenanceBadge } from '@/components/ds/ProvenanceBadge';
import { TimeClaimChip } from '@/components/ds/TimeClaimChip';
import { PageHeader } from '@/components/layout/PageHeader';
import { Button } from '@/components/ui/button';
import { errorMessage } from '@/features/auth/errors';
import { EVIDENCE_STATUS, SENSITIVITY, toCard } from '@/features/cases/labels';
import { Loading, ProblemState } from '@/features/cases/states';
import { ExtractedPanel } from '@/features/analysis/ExtractedPanel';
import { AnomaliesPanel } from '@/features/anomalies/AnomaliesPanel';
import { CustodyPanel } from '@/features/custody/CustodyPanel';
import { EvidenceViewer } from '@/features/evidence/EvidenceViewer';
import { MalwareScanPanel } from '@/features/evidence/MalwareScanPanel';
import { Sec63Panel } from '@/features/legal/Sec63Panel';
import { QrDialog } from '@/features/verification/QrDialog';
import { formatBytes, formatInstant } from '@/lib/format';

export const Route = createFileRoute('/_app/evidence/$evidenceId')({ component: Page });

function Page() {
  const { evidenceId } = Route.useParams();
  const ev = useGetEvidence(evidenceId);
  if (ev.isPending)
    return (
      <section aria-label="Evidence" className="raised rounded-card border border-line-subtle">
        <Loading label="Loading evidence" />
      </section>
    );
  if (ev.isError)
    return (
      <section aria-label="Evidence" className="raised rounded-card border border-line-subtle">
        <ProblemState
          error={ev.error}
          what="this evidence item"
          onRetry={() => void ev.refetch()}
        />
      </section>
    );
  return <Detail e={ev.data} />;
}

const MISSING: Record<string, string> = {
  capturedAt: 'Capture time',
  location: 'Location',
  tsaToken: 'Trusted timestamp',
};

function Detail({ e }: { e: EvidenceDetail }) {
  const card = toCard(e);
  return (
    <>
      <div className="flex flex-col gap-3">
        <Link
          to="/cases/$caseId"
          params={{ caseId: e.caseId }}
          className="text-body-s text-text-secondary hover:text-text-primary"
        >
          ← {e.caseCode}
        </Link>
        <PageHeader eyebrow={e.code} title={e.title}>
          {e.description ?? undefined}
        </PageHeader>
        <div className="flex flex-wrap items-center gap-2">
          <IntegritySeal state={e.integrity} size="sm" withLabel />
          <span className="text-body-s text-text-secondary">{EVIDENCE_STATUS[e.status]}</span>
          <LedgerStatus onLedger={e.onLedger} />
          <ProvenanceBadge provenance={card.provenance} />
          {e.onLedger && <QrDialog evidenceId={e.id} code={e.code} />}
          {e.sensitivity !== 'NORMAL' && (
            <span className="text-caption font-medium text-text-secondary">
              {SENSITIVITY[e.sensitivity]}
            </span>
          )}
        </div>
      </div>
      {e.integrity === 'MISMATCH' && (
        <p role="alert" className="rounded-card border border-state-mismatch px-4 py-3 text-body-s">
          <span className="font-semibold">Integrity mismatch.</span> No stored copy matches the
          registered fingerprint, so content is blocked. The ledger record and custody history are
          unchanged; report this to your supervisor.
        </p>
      )}
      <div className="grid gap-6 xl:grid-cols-[minmax(0,1fr)_24rem]">
        <div className="flex flex-col gap-6">
          <ContentTabs e={e} />
          <CustodyPanel evidenceId={e.id} />
          <Sec63Panel evidenceId={e.id} />
        </div>
        <aside className="flex flex-col gap-4">
          <Metadata e={e} />
          <MalwareScanPanel e={e} />
          <Storage e={e} />
        </aside>
      </div>
    </>
  );
}

type Tab = 'content' | 'extracted' | 'flags';

/** Original content and, for originals, what analysis extracted from it (P2.3). */
function ContentTabs({ e }: { e: EvidenceDetail }) {
  const [tab, setTab] = useState<Tab>('content');
  const tabs: Array<[Tab, string]> =
    e.source === 'DERIVED'
      ? [['content', 'Content']]
      : [
          ['content', 'Content'],
          ['extracted', 'Extracted'],
          ['flags', 'Screening flags'],
        ];
  return (
    <section aria-label="Content" className="raised rounded-card border border-line-subtle">
      <div
        role="tablist"
        aria-label="Content views"
        className="flex gap-1 border-b border-line-subtle px-3"
      >
        {tabs.map(([id, label]) => (
          <button
            key={id}
            type="button"
            role="tab"
            id={`tab-${id}`}
            aria-selected={tab === id}
            aria-controls={`panel-${id}`}
            onClick={() => setTab(id)}
            className={`-mb-px border-b-2 px-3 py-2 text-body-s ${
              tab === id
                ? 'border-brand-brass font-semibold text-text-primary'
                : 'border-transparent text-text-secondary hover:text-text-primary'
            }`}
          >
            {label}
          </button>
        ))}
      </div>
      <div role="tabpanel" id={`panel-${tab}`} aria-labelledby={`tab-${tab}`} className="p-4">
        {tab === 'content' ? (
          <EvidenceViewer evidence={e} />
        ) : tab === 'extracted' ? (
          <ExtractedPanel evidenceId={e.id} sha256={e.sha256} />
        ) : (
          <AnomaliesPanel caseId={e.caseId} evidenceId={e.id} />
        )}
      </div>
    </section>
  );
}

function Row({ label, children }: { label: string; children: React.ReactNode }) {
  return (
    <div className="flex flex-col gap-0.5">
      <dt className="text-caption text-text-secondary">{label}</dt>
      <dd className="text-body-s text-text-primary">{children}</dd>
    </div>
  );
}

/** Declared type vs the file's first bytes, checked at ingest: an observed fact, never acted on. */
function ContentTypeCheck({
  declared,
  check,
}: {
  declared: string;
  check: EvidenceDetail['metadata']['contentType'];
}) {
  if (check.agrees === null)
    return (
      <span className="text-text-secondary">
        {check.detected === null
          ? 'No known file signature to compare with (common for text).'
          : 'Not checked.'}
      </span>
    );
  if (check.agrees) return <span>Bytes match the declared type</span>;
  return (
    <span role="note" className="text-state-mismatch">
      Declared {declared}, but the bytes look like {check.detected}. The file is kept exactly as
      received; check how it was exported.
    </span>
  );
}

function Metadata({ e }: { e: EvidenceDetail }) {
  const md = e.metadata;
  return (
    <section
      aria-label="Fingerprint and metadata"
      className="raised flex flex-col gap-4 rounded-card border border-line-subtle p-4"
    >
      <h2 className="text-heading font-semibold">Fingerprint</h2>
      <HashGlyph sha256={e.sha256} size="md" showHex />
      <dl className="flex flex-col gap-3">
        <Row label="File">
          <span className="font-mono">{e.originalFilename}</span> · {formatBytes(e.sizeBytes)} ·{' '}
          {e.mimeType}
        </Row>
        <Row label="Content type">
          <ContentTypeCheck declared={e.mimeType} check={md.contentType} />
        </Row>
        <Row label="Received">
          <TimeClaimChip claim={{ value: md.receivedAt.value, source: md.receivedAt.source }} />
        </Row>
        <Row label="Captured">
          {md.capturedAt ? (
            <TimeClaimChip
              claim={{
                value: md.capturedAt.value,
                source: md.capturedAt.source,
                ...(md.capturedAt.uncertaintySec !== null
                  ? { uncertaintySec: md.capturedAt.uncertaintySec }
                  : {}),
              }}
            />
          ) : (
            'Not recorded'
          )}
        </Row>
        <Row label="Location">
          {md.location
            ? `${md.location.lat.toFixed(5)}, ${md.location.lon.toFixed(5)} (${md.location.source})`
            : 'Not recorded'}
        </Row>
        <Row label="Trusted timestamp">
          <TsaRow evidenceId={e.id} />
        </Row>
        <Row label="Uploaded by">
          <span className="inline-flex items-center gap-2">
            {e.uploadedBy.name} <OrgChip org={e.uploadedBy.org} />
          </span>
        </Row>
        {md.missingFields.length > 0 && (
          <Row label="Missing">
            {md.missingFields.map((f) => MISSING[f] ?? f).join(', ')}
            {e.source === 'WEB_UPLOAD'
              ? ' — a web upload carries no trustworthy capture time or place.'
              : '.'}
          </Row>
        )}
      </dl>
    </section>
  );
}

/** RFC 3161 token, re-verified by the server against the TSA's CA each time it is shown (P2.1). */
function TsaRow({ evidenceId }: { evidenceId: string }) {
  const tsa = useCheckEvidenceTsa(evidenceId, { query: { retry: false } });
  if (tsa.isPending) return <span className="text-text-secondary">Checking…</span>;
  if (tsa.isError)
    return (
      <span className="text-text-secondary">
        {(tsa.error as { status?: number }).status === 404
          ? 'None: the capture time rests on the device or server clock only.'
          : 'Could not be checked right now.'}
      </span>
    );
  const t = tsa.data;
  return (
    <span className="flex flex-col gap-1">
      <TimeClaimChip claim={{ value: t.genTime, source: 'TSA' }} />
      <span className="text-caption text-text-secondary">
        {t.verified ? 'Token verified' : `Token did not verify: ${t.detail ?? 'unknown reason'}`} ·{' '}
        {t.tsaName}
      </span>
    </span>
  );
}

function Storage({ e }: { e: EvidenceDetail }) {
  const queryClient = useQueryClient();
  const verify = useVerifyEvidence();
  const [error, setError] = useState<string | null>(null);
  const run = async () => {
    setError(null);
    try {
      await verify.mutateAsync({ id: e.id });
    } catch (err) {
      setError(errorMessage(err));
    } finally {
      await queryClient.invalidateQueries({ queryKey: getGetEvidenceQueryKey(e.id) });
    }
  };
  return (
    <section
      aria-label="Stored copies"
      className="raised flex flex-col gap-4 rounded-card border border-line-subtle p-4"
    >
      <div className="flex items-center justify-between gap-3">
        <h2 className="text-heading font-semibold">Stored copies</h2>
        {e.can.verify && (
          <Button
            variant="secondary"
            size="sm"
            disabled={verify.isPending}
            onClick={() => void run()}
          >
            <ShieldCheck aria-hidden />
            {verify.isPending ? 'Checking…' : 'Run integrity check'}
          </Button>
        )}
      </div>
      {error && (
        <p role="alert" className="text-body-s text-state-mismatch">
          {error}
        </p>
      )}
      <ul className="flex flex-col gap-3">
        {e.storage.map((s) => (
          <li
            key={s.backend}
            className="flex flex-col gap-1 rounded-input border border-line-subtle p-3"
          >
            <span className="flex items-center justify-between gap-2 text-body-s font-medium">
              {s.backend === 'IPFS' ? 'Primary · private IPFS' : 'Replica · S3 (object lock)'}
              <span
                className={s.state === 'HEALTHY' ? 'text-state-verified' : 'text-state-mismatch'}
              >
                {s.state === 'HEALTHY'
                  ? 'Healthy'
                  : s.state === 'CORRUPT'
                    ? 'Corrupt'
                    : s.state === 'MISSING'
                      ? 'Missing'
                      : 'Unavailable'}
              </span>
            </span>
            <span className="truncate font-mono text-caption text-text-secondary" title={s.locator}>
              {s.locator}
            </span>
            <span className="text-caption text-text-tertiary">
              {s.lastVerifiedAt
                ? `Last verified ${formatInstant(s.lastVerifiedAt)}`
                : 'Not verified yet'}
            </span>
          </li>
        ))}
      </ul>
      {e.recentChecks.length > 0 && (
        <details className="text-body-s">
          <summary className="cursor-pointer text-text-secondary">
            Recent checks ({e.recentChecks.length})
          </summary>
          <ul className="mt-2 flex flex-col gap-1">
            {e.recentChecks.map((c) => (
              <li key={c.id} className="flex justify-between gap-2 text-caption">
                <span>
                  {c.backend ?? '—'} · {c.trigger.toLowerCase().replace('_', ' ')} ·{' '}
                  {c.scope === 'PLAINTEXT' ? 'decrypted + re-hashed' : 'ciphertext hash'}
                </span>
                <span
                  className={c.result === 'PASS' ? 'text-state-verified' : 'text-state-mismatch'}
                >
                  {c.result === 'PASS' ? 'Pass' : c.result === 'FAIL' ? 'Fail' : 'Unavailable'}
                </span>
              </li>
            ))}
          </ul>
        </details>
      )}
    </section>
  );
}
