import { useState } from 'react';
import { cn } from '@/lib/cn';
import {
  GLYPH_CELLS,
  GLYPH_COLS,
  diffCells,
  glyphCells,
  isSha256,
  shortHash,
  type GlyphTone,
} from '@/lib/hash-glyph';

const TONE_BG: Record<GlyphTone, string> = {
  brass: 'bg-brand-brass',
  fsl: 'bg-org-fsl',
  police: 'bg-org-police',
  court: 'bg-org-court',
};

const SIZES = {
  sm: { cell: 'size-1.5', gap: 'gap-px', pad: 'p-1', text: 'text-caption' },
  md: { cell: 'size-2.5', gap: 'gap-0.5', pad: 'p-1.5', text: 'text-mono' },
  lg: { cell: 'size-4', gap: 'gap-1', pad: 'p-2', text: 'text-mono' },
} as const;

export interface HashGlyphProps {
  sha256: string | null | undefined;
  size?: keyof typeof SIZES;
  showHex?: boolean;
  /** Side-by-side compare: highlight cells that differ from this hash. */
  compareWith?: string;
  copyable?: boolean;
  className?: string;
}

/** Deterministic visual fingerprint of a SHA-256 (docs/design-system.md#hashglyph). */
export function HashGlyph({
  sha256,
  size = 'md',
  showHex = true,
  compareWith,
  copyable = true,
  className,
}: HashGlyphProps) {
  const [copied, setCopied] = useState(false);
  const s = SIZES[size];

  if (!isSha256(sha256)) {
    return (
      <span
        className={cn(
          'inline-flex items-center gap-2 rounded-input border border-dashed border-line-strong px-2 py-1 hatched',
          className,
        )}
      >
        <span className={cn(s.text, 'font-mono text-text-secondary')}>hash — missing</span>
      </span>
    );
  }

  const hash = sha256.toLowerCase();
  const cells = glyphCells(hash);
  const diff = compareWith && isSha256(compareWith) ? diffCells(hash, compareWith) : null;
  const diffCount = diff?.filter(Boolean).length ?? 0;

  const copy = async () => {
    if (!copyable) return;
    try {
      await navigator.clipboard.writeText(hash);
      setCopied(true);
      setTimeout(() => setCopied(false), 1400);
    } catch {
      /* clipboard unavailable: nothing to do */
    }
  };

  const Wrapper = copyable ? 'button' : 'span';
  return (
    // relative: anchors the visually hidden live region, so it cannot stretch a scrolling page.
    <span className={cn('relative inline-flex flex-col gap-1', className)}>
      <Wrapper
        type={copyable ? 'button' : undefined}
        onClick={copyable ? copy : undefined}
        title={copyable ? `SHA-256 ${hash} — click to copy` : `SHA-256 ${hash}`}
        aria-label={`SHA-256 fingerprint ${shortHash(hash)}${copyable ? ', copy full hash' : ''}`}
        className={cn(
          'group inline-flex items-center gap-2 rounded-input border border-line-subtle bg-bg-sunken text-left',
          s.pad,
          copyable && 'cursor-copy hover:border-line-strong',
        )}
      >
        <span
          role="img"
          aria-hidden
          className={cn('grid shrink-0', s.gap)}
          style={{ gridTemplateColumns: `repeat(${GLYPH_COLS}, minmax(0, 1fr))` }}
          data-testid="hash-glyph-grid"
        >
          {cells.map((c) => {
            const differs = diff?.[c.index] ?? false;
            return (
              <span
                key={c.index}
                data-tone={c.tone}
                data-differs={diff ? String(differs) : undefined}
                className={cn(
                  s.cell,
                  'rounded-[1.5px]',
                  TONE_BG[c.tone],
                  differs && 'outline outline-1 outline-state-mismatch',
                )}
                style={{ opacity: diff && !differs ? 0.25 : c.intensity }}
              />
            );
          })}
        </span>
        {showHex && (
          <span
            className={cn(
              s.text,
              'font-mono tabular text-text-secondary group-hover:text-text-primary',
            )}
          >
            {copied ? 'copied ✓' : shortHash(hash)}
          </span>
        )}
      </Wrapper>
      <span aria-live="polite" className="sr-only">
        {copied ? 'Hash copied' : ''}
      </span>
      {diff && (
        <span className="text-caption text-text-secondary">
          {diffCount} of {GLYPH_CELLS} cells differ
        </span>
      )}
    </span>
  );
}
