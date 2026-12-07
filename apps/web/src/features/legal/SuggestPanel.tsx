import { useSuggestLegalSections, type LegalSuggestion } from '@lawvault/api-client-ts';
import { Sparkles, TriangleAlert } from 'lucide-react';
import { useState } from 'react';
import { EmptyState } from '@/components/ds/EmptyState';
import { Button } from '@/components/ui/button';
import { Label } from '@/components/ui/input';
import { errorMessage } from '@/features/auth/errors';
import { HitList, SectionView } from './LegalHits';

/** Section suggestions for a case (spec §14.3): candidates to review, each quoted from the stored text. */
export function SuggestPanel({ caseId }: { caseId: string }) {
  const suggest = useSuggestLegalSections();
  const [text, setText] = useState('');
  const [result, setResult] = useState<LegalSuggestion | null>(null);
  const [error, setError] = useState<string | null>(null);
  const [open, setOpen] = useState<{ act: string; section: string } | null>(null);

  const run = async () => {
    setError(null);
    try {
      setResult(
        await suggest.mutateAsync({
          id: caseId,
          data: text.trim().length >= 10 ? { text: text.trim() } : {},
        }),
      );
    } catch (e) {
      setError(errorMessage(e));
    }
  };

  return (
    <div className="grid gap-4 xl:grid-cols-[1fr_28rem]">
      <section className="raised flex flex-col rounded-card border border-line-subtle">
        <div className="flex flex-col gap-2 border-b border-line-subtle p-4">
          <Label htmlFor="suggest-text">Facts to match (optional)</Label>
          <textarea
            id="suggest-text"
            rows={3}
            placeholder="Leave empty to use the case title and description, or paste the FIR narrative."
            className="w-full rounded-input border border-line-strong bg-bg-sunken px-3 py-2 text-body"
            value={text}
            onChange={(e) => setText(e.target.value)}
          />
          <Button className="self-start" disabled={suggest.isPending} onClick={() => void run()}>
            <Sparkles aria-hidden /> {suggest.isPending ? 'Searching…' : 'Suggest sections'}
          </Button>
          {error && (
            <p role="alert" className="text-body-s text-state-mismatch">
              {error}
            </p>
          )}
        </div>
        {result && (
          <>
            <p className="flex items-start gap-2 border-b border-line-subtle bg-truth-suggested/10 p-4 text-body-s">
              <Sparkles aria-hidden className="mt-0.5 size-4 shrink-0 text-truth-suggested" />
              {result.notice}
            </p>
            {result.lowConfidence && result.items.length > 0 && (
              <p className="flex items-start gap-2 p-4 text-body-s text-state-pending">
                <TriangleAlert aria-hidden className="mt-0.5 size-4 shrink-0" />
                Weak match: few words of the facts appear in these sections. Treat them as starting
                points only.
              </p>
            )}
            {result.items.length === 0 ? (
              <EmptyState
                title={result.corpusEmpty ? 'No official text loaded yet' : 'No candidate sections'}
                body={
                  result.corpusEmpty
                    ? 'Suggestions need the BNS, BNSS and BSA texts to be ingested first.'
                    : 'Nothing in the stored text matches these facts. Add more detail and try again.'
                }
              />
            ) : (
              <HitList
                hits={result.items}
                suggested
                onOpen={(h) => setOpen({ act: h.act, section: h.section })}
              />
            )}
          </>
        )}
      </section>
      <aside className="raised rounded-card border border-line-subtle p-4">
        {open ? (
          <SectionView act={open.act} section={open.section} />
        ) : (
          <p className="text-body-s text-text-secondary">
            Open a citation to read the whole section before relying on it.
          </p>
        )}
      </aside>
    </div>
  );
}
