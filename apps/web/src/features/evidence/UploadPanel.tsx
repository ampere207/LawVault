import type { Sensitivity } from '@lawvault/api-client-ts';
import { getListCaseEvidenceQueryKey, getGetCaseQueryKey } from '@lawvault/api-client-ts';
import { useQueryClient } from '@tanstack/react-query';
import { Link } from '@tanstack/react-router';
import { CheckCircle2, CircleAlert, FileUp, Loader2, X } from 'lucide-react';
import { useCallback, useRef, useState, type DragEvent } from 'react';
import { Button } from '@/components/ui/button';
import { cn } from '@/lib/cn';
import { formatBytes } from '@/lib/format';
import { runUpload, UPLOAD_FAILURE, type UploadDeps, type UploadProgress } from './upload';

interface Item extends UploadProgress {
  key: string;
  name: string;
  size: number;
  ctrl: AbortController;
}

const PHASE_LABEL: Record<UploadProgress['phase'], string> = {
  hashing: 'Fingerprinting (SHA-256) on this computer',
  declaring: 'Registering the upload',
  sending: 'Uploading',
  sealing: 'Encrypting, storing on two backends and verifying',
  done: 'Stored and verified',
  failed: 'Not stored',
};

export interface UploadPanelProps {
  caseId: string;
  /** Injected in tests; the live tus/worker implementation otherwise. */
  deps?: UploadDeps;
}

/**
 * Drag-and-drop evidence upload. Every file is fingerprinted in the browser first; the server re-hashes after
 * upload and refuses a mismatch, so what is stored is provably what was selected here.
 */
export function UploadPanel({ caseId, deps }: UploadPanelProps) {
  const queryClient = useQueryClient();
  const [items, setItems] = useState<Item[]>([]);
  const [dragging, setDragging] = useState(false);
  const [sensitivity, setSensitivity] = useState<Sensitivity>('NORMAL');
  const input = useRef<HTMLInputElement>(null);

  const update = (key: string, p: Partial<Item>) =>
    setItems((xs) => xs.map((x) => (x.key === key ? { ...x, ...p } : x)));

  const start = useCallback(
    (files: FileList | File[]) => {
      for (const file of Array.from(files)) {
        const key = crypto.randomUUID();
        const ctrl = new AbortController();
        setItems((xs) => [
          { key, name: file.name, size: file.size, ctrl, phase: 'hashing', fraction: 0 },
          ...xs,
        ]);
        void runUpload(
          caseId,
          file,
          { title: file.name, sensitivity },
          (p) => update(key, p),
          deps,
          ctrl.signal,
        ).then(async (final) => {
          if (final.phase === 'done') {
            await queryClient.invalidateQueries({ queryKey: getListCaseEvidenceQueryKey(caseId) });
            await queryClient.invalidateQueries({ queryKey: getGetCaseQueryKey(caseId) });
          }
        });
      }
    },
    [caseId, deps, queryClient, sensitivity],
  );

  const onDrop = (e: DragEvent) => {
    e.preventDefault();
    setDragging(false);
    if (e.dataTransfer.files.length) start(e.dataTransfer.files);
  };

  return (
    <section aria-label="Add evidence" className="flex flex-col gap-3">
      <div
        onDragOver={(e) => {
          e.preventDefault();
          setDragging(true);
        }}
        onDragLeave={() => setDragging(false)}
        onDrop={onDrop}
        className={cn(
          'flex flex-col items-center gap-3 rounded-card border border-dashed border-line-strong px-6 py-8 text-center',
          dragging && 'border-brand-brass bg-bg-overlay',
        )}
      >
        <FileUp aria-hidden className="size-8 text-text-tertiary" />
        <p className="text-body text-text-primary">Drop files here to add them as evidence</p>
        <p className="max-w-md text-body-s text-text-secondary">
          Each file is fingerprinted on this computer before upload, then encrypted and stored on
          two independent backends. Nothing is recorded until both copies are verified.
        </p>
        <div className="flex flex-wrap items-center justify-center gap-3">
          <Button variant="secondary" onClick={() => input.current?.click()}>
            Choose files
          </Button>
          <label htmlFor="upload-sensitivity" className="text-body-s text-text-secondary">
            Sensitivity
          </label>
          <select
            id="upload-sensitivity"
            value={sensitivity}
            onChange={(e) => setSensitivity(e.target.value as Sensitivity)}
            className="h-9 rounded-input border border-line-subtle bg-bg-sunken px-2 text-body-s"
          >
            <option value="NORMAL">Normal</option>
            <option value="RESTRICTED">Restricted</option>
            <option value="SEALED">Sealed</option>
          </select>
        </div>
        <input
          ref={input}
          type="file"
          multiple
          hidden
          aria-label="Choose evidence files"
          onChange={(e) => {
            if (e.target.files?.length) start(e.target.files);
            e.target.value = '';
          }}
        />
      </div>

      {items.length > 0 && (
        <ul aria-label="Uploads" className="flex flex-col gap-2">
          {items.map((it) => (
            <UploadRow
              key={it.key}
              item={it}
              onCancel={() => it.ctrl.abort()}
              onDismiss={() => setItems((xs) => xs.filter((x) => x.key !== it.key))}
            />
          ))}
        </ul>
      )}
    </section>
  );
}

function UploadRow({
  item,
  onCancel,
  onDismiss,
}: {
  item: Item;
  onCancel: () => void;
  onDismiss: () => void;
}) {
  const busy = item.phase !== 'done' && item.phase !== 'failed';
  const pct = Math.round(item.fraction * 100);
  const showBar = item.phase === 'hashing' || item.phase === 'sending';
  return (
    <li className="raised flex items-center gap-3 rounded-card border border-line-subtle px-4 py-3">
      {item.phase === 'done' ? (
        <CheckCircle2 aria-hidden className="size-5 shrink-0 text-state-verified" />
      ) : item.phase === 'failed' ? (
        <CircleAlert aria-hidden className="size-5 shrink-0 text-state-mismatch" />
      ) : (
        <Loader2 aria-hidden className="size-5 shrink-0 animate-spin text-text-tertiary" />
      )}
      <div className="flex min-w-0 flex-1 flex-col gap-1">
        <div className="flex items-baseline justify-between gap-3">
          <span className="truncate text-body font-medium">{item.name}</span>
          <span className="shrink-0 font-mono text-caption text-text-tertiary">
            {formatBytes(item.size)}
          </span>
        </div>
        <span role="status" className="text-body-s text-text-secondary">
          {PHASE_LABEL[item.phase]}
          {showBar ? ` · ${pct}%` : ''}
          {item.phase === 'failed' && item.failureCode
            ? ` — ${UPLOAD_FAILURE[item.failureCode] ?? `Error ${item.failureCode}.`}`
            : ''}
        </span>
        {showBar && (
          <div
            role="progressbar"
            aria-label={`${PHASE_LABEL[item.phase]}: ${item.name}`}
            aria-valuemin={0}
            aria-valuemax={100}
            aria-valuenow={pct}
            className="h-1 overflow-hidden rounded-full bg-bg-overlay"
          >
            <div
              className="h-full bg-brand-brass transition-[width]"
              style={{ width: `${pct}%` }}
            />
          </div>
        )}
      </div>
      {item.phase === 'done' && item.evidenceId && (
        <Link
          to="/evidence/$evidenceId"
          params={{ evidenceId: item.evidenceId }}
          className="text-body-s font-medium text-brand-brass underline-offset-4 hover:underline"
        >
          Open
        </Link>
      )}
      {busy && item.phase !== 'sealing' ? (
        <Button variant="ghost" size="sm" onClick={onCancel} aria-label={`Cancel ${item.name}`}>
          Cancel
        </Button>
      ) : !busy ? (
        <Button variant="ghost" size="sm" onClick={onDismiss} aria-label={`Dismiss ${item.name}`}>
          <X aria-hidden className="size-4" />
        </Button>
      ) : null}
    </li>
  );
}
