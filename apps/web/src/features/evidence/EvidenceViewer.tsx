import {
  getGetEvidenceContentUrl,
  getGetEvidenceQueryKey,
  lvFetchRaw,
  type EvidenceDetail,
} from '@lawvault/api-client-ts';
import { hashesEqual } from '@lawvault/lv-crypto-ts';
import { useQueryClient } from '@tanstack/react-query';
import { Eye, Lock } from 'lucide-react';
import { useEffect, useRef, useState } from 'react';
import { IntegritySeal } from '@/components/ds/IntegritySeal';
import { Button } from '@/components/ui/button';
import { errorMessage } from '@/features/auth/errors';
import { formatBytes } from '@/lib/format';
import { hashBlob } from './hash';

type View =
  | { s: 'idle' }
  | { s: 'loading'; fraction: number }
  | { s: 'hashing'; fraction: number }
  | { s: 'verified'; url: string; servedFrom: string | null; watermark: string | null }
  | { s: 'mismatch'; computed: string }
  | { s: 'error'; message: string };

const PREVIEW = ['IMAGE', 'VIDEO', 'AUDIO'] as const;

/**
 * Views evidence content. The server only serves a copy it has fully verified; this component then re-hashes the
 * received bytes in the browser and compares them with the registered fingerprint before showing anything — the
 * Verified seal means this computer checked it, not just the server. Opening content is logged as an access.
 */
export function EvidenceViewer({ evidence }: { evidence: EvidenceDetail }) {
  const queryClient = useQueryClient();
  const [view, setView] = useState<View>({ s: 'idle' });
  const urlRef = useRef<string | null>(null);
  useEffect(
    () => () => {
      if (urlRef.current) URL.revokeObjectURL(urlRef.current);
    },
    [],
  );

  if (!evidence.can.viewContent)
    return (
      <Panel>
        <Lock aria-hidden className="size-8 text-text-tertiary" />
        <p className="max-w-sm text-body text-text-secondary">
          {evidence.integrity === 'MISMATCH'
            ? 'Content is blocked: no stored copy matches the registered fingerprint.'
            : evidence.malwareScan?.blocked
              ? 'Download blocked: the malware scanner flagged this file. A supervisor must review it first.'
              : evidence.sensitivity === 'SEALED'
                ? 'Sealed — viewing needs an approved request.'
                : 'Your role cannot view this item’s content.'}
        </p>
      </Panel>
    );

  const open = async () => {
    setView({ s: 'loading', fraction: 0 });
    try {
      const res = await lvFetchRaw(getGetEvidenceContentUrl(evidence.id));
      const blob = await readWithProgress(res, evidence.sizeBytes, (f) =>
        setView({ s: 'loading', fraction: f }),
      );
      setView({ s: 'hashing', fraction: 0 });
      const computed = await hashBlob(blob, {
        onProgress: (b) => setView({ s: 'hashing', fraction: blob.size ? b / blob.size : 1 }),
      });
      const header = res.headers.get('x-evidence-sha256');
      const ok =
        hashesEqual(computed, evidence.sha256) &&
        (header === null || hashesEqual(header, evidence.sha256));
      if (!ok) return setView({ s: 'mismatch', computed });
      const url = URL.createObjectURL(new Blob([blob], { type: evidence.mimeType }));
      urlRef.current = url;
      setView({
        s: 'verified',
        url,
        servedFrom: res.headers.get('x-served-from'),
        watermark: readWatermark(res.headers.get('x-lv-watermark')),
      });
    } catch (e) {
      setView({ s: 'error', message: errorMessage(e) });
    } finally {
      // The server records its own checks on access; show them.
      void queryClient.invalidateQueries({ queryKey: getGetEvidenceQueryKey(evidence.id) });
    }
  };

  switch (view.s) {
    case 'idle':
      return (
        <Panel>
          <IntegritySeal state="UNVERIFIED" size="lg" />
          <p className="max-w-sm text-body text-text-secondary">
            Opening the content is logged. The bytes are re-hashed here and compared with the
            registered fingerprint before they are shown.
          </p>
          <Button onClick={() => void open()}>
            <Eye aria-hidden />
            View and verify ({formatBytes(evidence.sizeBytes)})
          </Button>
        </Panel>
      );
    case 'loading':
    case 'hashing':
      return (
        <Panel>
          <IntegritySeal state="PENDING" size="lg" />
          <p role="status" className="text-body text-text-secondary">
            {view.s === 'loading' ? 'Retrieving verified copy' : 'Re-hashing on this computer'} ·{' '}
            {Math.round(view.fraction * 100)}%
          </p>
        </Panel>
      );
    case 'mismatch':
      return (
        <Panel>
          <IntegritySeal state="MISMATCH" size="lg" withLabel />
          <p role="alert" className="max-w-sm text-body text-text-primary">
            The bytes received do not match the registered fingerprint. They are not shown. Report
            this to your supervisor.
          </p>
        </Panel>
      );
    case 'error':
      return (
        <Panel>
          <IntegritySeal state="UNAVAILABLE" size="lg" />
          <p role="alert" className="max-w-sm text-body text-text-secondary">
            {view.message}
          </p>
          <Button variant="secondary" onClick={() => void open()}>
            Try again
          </Button>
        </Panel>
      );
    case 'verified':
      return (
        <div className="flex flex-col gap-3">
          <div className="flex flex-wrap items-center gap-3">
            <IntegritySeal state="VERIFIED" size="md" stamp withLabel />
            <span className="text-body-s text-text-secondary">
              Re-hashed on this computer: matches the registered SHA-256
              {view.servedFrom
                ? ` · served from ${view.servedFrom === 'IPFS' ? 'primary (IPFS)' : 'replica (S3)'}`
                : ''}
            </span>
          </div>
          {view.watermark ? (
            <>
              <p className="text-body-s text-text-secondary">
                {evidence.sensitivity === 'SEALED' ? 'Sealed' : 'Restricted'} item: the preview is
                marked with your name and the time of access ({view.watermark}).
              </p>
              <div className="relative">
                <Preview kind={evidence.mediaType} url={view.url} title={evidence.title} />
                <Watermark text={view.watermark} />
              </div>
            </>
          ) : (
            <Preview kind={evidence.mediaType} url={view.url} title={evidence.title} />
          )}
        </div>
      );
  }
}

/** The server's watermark text; null when absent or not decodable (then nothing is drawn, nothing guessed). */
export function readWatermark(header: string | null): string | null {
  if (!header) return null;
  try {
    return decodeURIComponent(header);
  } catch {
    return null;
  }
}

/** Tiled, rotated viewer mark over the preview. It lets clicks through so media controls keep working. */
function Watermark({ text }: { text: string }) {
  return (
    <div
      aria-hidden
      data-testid="watermark"
      className="pointer-events-none absolute inset-0 overflow-hidden rounded-card select-none"
    >
      <div className="absolute -inset-1/2 flex -rotate-[24deg] flex-col justify-center gap-16">
        {Array.from({ length: 10 }, (_, row) => (
          <p
            key={row}
            className="font-mono text-mono whitespace-pre text-text-primary opacity-30 [text-shadow:0_0_2px_var(--lv-color-bg-base)]"
            style={{ paddingLeft: `${(row % 2) * 8}rem` }}
          >
            {Array.from({ length: 6 }, () => text).join('      ')}
          </p>
        ))}
      </div>
    </div>
  );
}

function Panel({ children }: { children: React.ReactNode }) {
  return (
    <div className="flex min-h-64 flex-col items-center justify-center gap-4 rounded-card border border-line-subtle bg-bg-sunken px-6 py-10 text-center">
      {children}
    </div>
  );
}

function Preview({
  kind,
  url,
  title,
}: {
  kind: EvidenceDetail['mediaType'];
  url: string;
  title: string;
}) {
  if (!(PREVIEW as readonly string[]).includes(kind))
    return (
      <Panel>
        <p className="max-w-sm text-body text-text-secondary">
          No in-browser preview for this file type. Exporting an original needs a reasoned download
          request (arrives with custody transfers).
        </p>
      </Panel>
    );
  if (kind === 'IMAGE')
    return (
      <img
        src={url}
        alt={title}
        className="max-h-[70vh] w-full rounded-card border border-line-subtle bg-bg-sunken object-contain"
      />
    );
  if (kind === 'VIDEO')
    return (
      // Evidence has no caption track; the transcript arrives with content intelligence (P2.3).
      // eslint-disable-next-line jsx-a11y/media-has-caption
      <video
        src={url}
        controls
        className="max-h-[70vh] w-full rounded-card border border-line-subtle"
      />
    );
  // eslint-disable-next-line jsx-a11y/media-has-caption
  return <audio src={url} controls className="w-full" />;
}

async function readWithProgress(res: Response, expected: number, onFraction: (f: number) => void) {
  if (!res.body) return res.blob();
  const reader = res.body.getReader();
  const parts: Uint8Array[] = [];
  let got = 0;
  for (;;) {
    const { done, value } = await reader.read();
    if (done) break;
    parts.push(value);
    got += value.byteLength;
    onFraction(expected ? Math.min(1, got / expected) : 1);
  }
  return new Blob(parts as BlobPart[]);
}
