import { createFileRoute } from '@tanstack/react-router';
import { useState } from 'react';
import { PageHeader } from '@/components/layout/PageHeader';
import { Button } from '@/components/ui/button';
import { Input, Label } from '@/components/ui/input';

export const Route = createFileRoute('/_app/verify')({ component: Page });

const PORTAL =
  (import.meta.env.VITE_VERIFY_BASE_URL as string | undefined) ?? 'http://localhost:4174';

function Page() {
  const [link, setLink] = useState('');
  const token = link.includes('/v/') ? link.slice(link.lastIndexOf('/v/') + 3).trim() : link.trim();
  return (
    <>
      <PageHeader eyebrow="Integrity" title="Verify">
        Check a copy of a file against its registered fingerprint. Issue a verification QR from any
        evidence item on the ledger; anyone can then check it in the public portal without signing
        in. The file never leaves their device.
      </PageHeader>
      <form
        className="raised flex max-w-2xl flex-col gap-3 rounded-card border border-line-subtle p-4"
        onSubmit={(e) => {
          e.preventDefault();
          if (token) window.open(`${PORTAL}/v/${encodeURIComponent(token)}`, '_blank', 'noopener');
        }}
      >
        <Label htmlFor="verify-link">Verification link or code</Label>
        <Input id="verify-link" value={link} onChange={(e) => setLink(e.target.value)} />
        <div>
          <Button type="submit" disabled={!token}>
            Open in verify portal
          </Button>
        </div>
      </form>
    </>
  );
}
