import {
  getGetDossierManifestUrl,
  getGetDossierPdfUrl,
  getListDossiersQueryKey,
  lvFetchRaw,
  useCreateDossier,
  useListDossiers,
  type Dossier,
} from '@lawvault/api-client-ts';
import { hashesEqual } from '@lawvault/lv-crypto-ts';
import { useQueryClient } from '@tanstack/react-query';
import {
  Download,
  ExternalLink,
  FileCheck2,
  FileText,
  OctagonX,
  TriangleAlert,
} from 'lucide-react';
import { useState } from 'react';
import { EmptyState } from '@/components/ds/EmptyState';
import { HashGlyph } from '@/components/ds/HashGlyph';
import { Button } from '@/components/ui/button';
import { errorMessage } from '@/features/auth/errors';
import { Loading, ProblemState } from '@/features/cases/states';
import { hashBlob } from '@/features/evidence/hash';
import { cn } from '@/lib/cn';
import { formatBytes, formatInstant } from '@/lib/format';

const STATUS: Record<Dossier['status'], { label: string; tone: string }> = {
  REGISTERED: { label: 'Registered on ledger', tone: 'border-state-verified text-state-verified' },
  REGISTERING: { label: 'Waiting for ledger', tone: 'border-state-pending text-state-pending' },
  FAILED: { label: 'Ledger refused', tone: 'border-state-mismatch text-state-mismatch' },
};

function saveBlob(blob: Blob, filename: string) {
  const url = URL.createObjectURL(blob);
  const a = document.createElement('a');
  a.href = url;
  a.download = filename;
  a.click();
  setTimeout(() => URL.revokeObjectURL(url), 10_000);
}

/**
 * Case dossier builder (spec §15): generates a signed PDF + signed manifest and registers both hashes on the
 * ledger. Compliance warnings do not block generation; they are printed in the dossier for the reader.
 */
export function DossierPanel({ caseId, canGenerate }: { caseId: string; canGenerate: boolean }) {
  const qc = useQueryClient();
  const q = useListDossiers(caseId);
  const [key, setKey] = useState(() => crypto.randomUUID());
  const create = useCreateDossier({ request: { headers: { 'Idempotency-Key': key } } });
  const [error, setError] = useState<string | null>(null);

  const generate = async () => {
    setError(null);
    try {
      await create.mutateAsync({ id: caseId, data: {} });
      setKey(crypto.randomUUID());
      await qc.invalidateQueries({ queryKey: getListDossiersQueryKey(caseId) });
    } catch (e) {
      setError(errorMessage(e));
    }
  };

  return (
    <section
      aria-label="Dossiers"
      className="raised flex flex-col rounded-card border border-line-subtle"
    >
      <header className="flex flex-col gap-3 border-b border-line-subtle p-4 md:flex-row md:items-center md:justify-between">
        <div className="flex max-w-2xl flex-col gap-1">
          <h2 className="text-title">Case dossier</h2>
          <p className="text-body-s text-text-secondary">
            A signed PDF of every item, its custody, compliance flags and certificates, with a
            signed manifest. Both hashes are registered on the ledger so a recipient can check them.
            Blockers and warnings do not stop generation: they are printed in the dossier. A dossier
            supports court-readiness; it does not decide admissibility.
          </p>
        </div>
        {canGenerate && (
          <Button disabled={create.isPending} onClick={() => void generate()}>
            <FileText aria-hidden />
            {create.isPending ? 'Generating…' : 'Generate dossier'}
          </Button>
        )}
      </header>
      {error && (
        <p role="alert" className="border-b border-line-subtle p-4 text-body-s text-state-mismatch">
          {error}
        </p>
      )}
      {q.isPending ? (
        <Loading label="Loading dossiers" />
      ) : q.isError ? (
        <ProblemState error={q.error} what="dossiers" onRetry={() => void q.refetch()} />
      ) : q.data.items.length === 0 ? (
        <EmptyState
          title="No dossier yet"
          body={
            canGenerate
              ? 'Generate one when the case is ready to share. You can generate again later; each run is kept.'
              : 'The case team has not generated a dossier.'
          }
        />
      ) : (
        <ul className="divide-y divide-line-subtle">
          {q.data.items.map((d) => (
            <DossierRow key={d.id} d={d} />
          ))}
        </ul>
      )}
    </section>
  );
}

type Check =
  | { s: 'idle' }
  | { s: 'busy'; what: string }
  | { s: 'ok' }
  | { s: 'mismatch' }
  | { s: 'error'; message: string };

function DossierRow({ d }: { d: Dossier }) {
  const [check, setCheck] = useState<Check>({ s: 'idle' });
  const st = STATUS[d.status];

  const downloadPdf = async () => {
    setCheck({ s: 'busy', what: 'Downloading and checking the PDF' });
    try {
      const res = await lvFetchRaw(getGetDossierPdfUrl(d.id));
      const blob = await res.blob();
      const computed = await hashBlob(blob);
      // The browser re-hashes the file before saving it: a copy that does not match is never handed over.
      if (!hashesEqual(computed, d.pdfSha256)) return setCheck({ s: 'mismatch' });
      saveBlob(new Blob([blob], { type: 'application/pdf' }), `${d.code}.pdf`);
      setCheck({ s: 'ok' });
    } catch (e) {
      setCheck({ s: 'error', message: errorMessage(e) });
    }
  };

  const downloadManifest = async () => {
    setCheck({ s: 'busy', what: 'Downloading the manifest' });
    try {
      const res = await lvFetchRaw(getGetDossierManifestUrl(d.id));
      saveBlob(await res.blob(), `${d.code}-manifest.json`);
      setCheck({ s: 'idle' });
    } catch (e) {
      setCheck({ s: 'error', message: errorMessage(e) });
    }
  };

  return (
    <li className="flex flex-col gap-3 p-4">
      <div className="flex flex-wrap items-center gap-3">
        <span className="font-mono text-body font-medium">{d.code}</span>
        <span className={cn('rounded-input border px-2 py-0.5 text-caption font-medium', st.tone)}>
          {st.label}
        </span>
        {d.blockers > 0 && (
          <span className="flex items-center gap-1 text-caption text-state-mismatch">
            <OctagonX aria-hidden className="size-4" />
            {d.blockers} blocker{d.blockers === 1 ? '' : 's'}
          </span>
        )}
        {d.warnings > 0 && (
          <span className="flex items-center gap-1 text-caption text-state-pending">
            <TriangleAlert aria-hidden className="size-4" />
            {d.warnings} warning{d.warnings === 1 ? '' : 's'}
          </span>
        )}
        <span className="text-caption text-text-secondary">
          {d.evidenceCount} item{d.evidenceCount === 1 ? '' : 's'} · {formatBytes(d.pdfSize)} ·{' '}
          {d.createdBy?.name ?? 'unknown'} · {formatInstant(d.createdAt)}
        </span>
      </div>
      <dl className="grid gap-x-6 gap-y-2 text-body-s md:grid-cols-[auto_1fr]">
        <dt className="text-text-secondary">PDF SHA-256</dt>
        <dd>
          <HashGlyph sha256={d.pdfSha256} />
        </dd>
        <dt className="text-text-secondary">Manifest SHA-256</dt>
        <dd>
          <HashGlyph sha256={d.manifestSha256} />
        </dd>
        <dt className="text-text-secondary">Trusted time</dt>
        <dd>
          {d.tsa ? (
            `${formatInstant(d.tsa.genTime)} from ${d.tsa.name}`
          ) : (
            <span className="rounded-input border border-dashed border-line-strong px-2 py-0.5 text-caption text-text-secondary">
              No RFC 3161 timestamp
            </span>
          )}
        </dd>
        <dt className="text-text-secondary">Ledger</dt>
        <dd className="font-mono text-caption break-all">{d.registeredTxId ?? 'not yet'}</dd>
        <dt className="text-text-secondary">PDF signature</dt>
        <dd className="text-caption text-text-secondary">
          LawVault demo certificate, not a CCA-licensed one. Rule set{' '}
          <span className="font-mono">{d.ruleSet}</span>.
        </dd>
      </dl>
      <div className="flex flex-wrap items-center gap-3">
        <Button
          variant="secondary"
          size="sm"
          disabled={check.s === 'busy'}
          onClick={() => void downloadPdf()}
        >
          <Download aria-hidden />
          PDF
        </Button>
        <Button
          variant="secondary"
          size="sm"
          disabled={check.s === 'busy'}
          onClick={() => void downloadManifest()}
        >
          <Download aria-hidden />
          Manifest
        </Button>
        <a
          href={d.verifyUrl}
          target="_blank"
          rel="noreferrer noopener"
          className="flex items-center gap-1 text-body-s text-brand-brass underline-offset-2 hover:underline"
        >
          <ExternalLink aria-hidden className="size-4" />
          Verify page
        </a>
        <span aria-live="polite" className="text-caption">
          {check.s === 'busy' && <span className="text-text-secondary">{check.what}…</span>}
          {check.s === 'ok' && (
            <span className="flex items-center gap-1 text-state-verified">
              <FileCheck2 aria-hidden className="size-4" />
              This computer re-hashed the PDF: it matches the registered hash.
            </span>
          )}
          {check.s === 'mismatch' && (
            <span className="text-state-mismatch">
              The downloaded PDF does not match its registered hash. It was not saved.
            </span>
          )}
          {check.s === 'error' && <span className="text-state-mismatch">{check.message}</span>}
        </span>
      </div>
    </li>
  );
}
