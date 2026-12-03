import { useIssueEvidenceQr } from '@lawvault/api-client-ts';
import { QrCode } from 'lucide-react';
import QRCode from 'qrcode';
import { useState } from 'react';
import { Button } from '@/components/ui/button';
import { Dialog, DialogContent } from '@/components/ui/dialog';
import { errorMessage } from '@/features/auth/errors';

/**
 * Issues a signed, PII-free verification QR for an item on the ledger (spec §15.3). Anyone who scans it can check a
 * copy of the file in the public verify portal without signing in.
 */
export function QrDialog({ evidenceId, code }: { evidenceId: string; code: string }) {
  const issue = useIssueEvidenceQr();
  const [open, setOpen] = useState(false);
  const [img, setImg] = useState<string | null>(null);
  const [url, setUrl] = useState<string | null>(null);
  const [error, setError] = useState<string | null>(null);

  const start = async () => {
    setOpen(true);
    setError(null);
    setImg(null);
    try {
      const r = await issue.mutateAsync({ id: evidenceId });
      setUrl(r.url);
      setImg(await QRCode.toDataURL(r.url, { margin: 1, width: 240, errorCorrectionLevel: 'M' }));
    } catch (e) {
      setError(errorMessage(e));
    }
  };

  return (
    <Dialog open={open} onOpenChange={setOpen}>
      <Button size="sm" variant="secondary" onClick={() => void start()}>
        <QrCode aria-hidden className="size-4" />
        Verification QR
      </Button>
      <DialogContent
        title={`Verification QR · ${code}`}
        description="Contains only the record id and fingerprint prefix, signed by LawVault — no names, locations or content."
        footer={
          <>
            {url && (
              <Button variant="ghost" onClick={() => void navigator.clipboard.writeText(url)}>
                Copy link
              </Button>
            )}
            <Button variant="secondary" onClick={() => setOpen(false)}>
              Close
            </Button>
          </>
        }
      >
        {issue.isPending && <p className="text-body-s text-text-secondary">Signing…</p>}
        {error && (
          <p role="alert" className="text-body-s text-state-mismatch">
            {error}
          </p>
        )}
        {img && url && (
          <div className="flex flex-col items-center gap-3">
            <img
              src={img}
              alt={`QR code linking to the public verification page for ${code}`}
              className="rounded-input bg-white p-2"
              width={240}
              height={240}
            />
            <a
              href={url}
              target="_blank"
              rel="noreferrer noopener"
              className="max-w-full truncate font-mono text-caption text-text-secondary hover:text-text-primary"
            >
              {url}
            </a>
          </div>
        )}
      </DialogContent>
    </Dialog>
  );
}
