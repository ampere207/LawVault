import { render, screen } from '@testing-library/react';
import { describe, expect, it } from 'vitest';
import { TooltipProvider } from '@/components/ui/tooltip';
import { SAMPLE_HASH_A, at } from '@/lib/fixtures';
import { EvidenceCard } from './EvidenceCard';
import { HashGlyph } from './HashGlyph';
import { IntegritySeal } from './IntegritySeal';
import { TimeClaimChip } from './TimeClaimChip';
import { TruthTag } from './TruthTag';
import type { ReactNode } from 'react';

const wrap = (ui: ReactNode) => render(<TooltipProvider>{ui}</TooltipProvider>);

describe('IntegritySeal', () => {
  it.each([
    ['VERIFIED', 'Integrity: Verified — matches the registered hash'],
    ['PENDING', 'Integrity: Verification pending'],
    ['MISMATCH', 'Integrity: Hash mismatch — escalated'],
    ['UNAVAILABLE', 'Integrity: Storage unavailable — not checked'],
    ['UNVERIFIED', 'Integrity: Not yet verified'],
  ] as const)('%s has an accessible name', (state, name) => {
    wrap(<IntegritySeal state={state} />);
    expect(screen.getByRole('img', { name })).toBeInTheDocument();
  });
});

describe('TimeClaimChip', () => {
  it('shows source and uncertainty as text, not colour only', () => {
    wrap(<TimeClaimChip claim={at('2026-03-14T08:33:22Z', 'DEVICE', 2)} />);
    expect(screen.getByText('· Device')).toBeInTheDocument();
    expect(screen.getByText('±2 s')).toBeInTheDocument();
  });
  it('shows missing time explicitly', () => {
    wrap(<TimeClaimChip claim={{ value: null, source: 'EXIF' }} />);
    expect(screen.getByText(/Time — missing/)).toBeInTheDocument();
  });
});

describe('HashGlyph', () => {
  it('renders 32 cells and the short hash', () => {
    wrap(<HashGlyph sha256={SAMPLE_HASH_A} />);
    expect(screen.getByTestId('hash-glyph-grid').children).toHaveLength(32);
    expect(screen.getByText('9f3a…c21e')).toBeInTheDocument();
  });
  it('renders a hatched placeholder for a missing hash', () => {
    wrap(<HashGlyph sha256={undefined} />);
    expect(screen.getByText('hash — missing')).toBeInTheDocument();
  });
});

describe('EvidenceCard', () => {
  it('never renders a thumbnail for SEALED evidence', () => {
    wrap(
      <EvidenceCard
        evidence={{
          code: 'LV-EV-2026-000001',
          title: 'Sealed item',
          mediaType: 'IMAGE',
          sha256: SAMPLE_HASH_A,
          integrity: 'VERIFIED',
          provenance: { kind: 'WEB_UPLOAD' },
          capturedAt: at('2026-03-14T08:33:22Z', 'SERVER'),
          holderOrg: 'POLICE',
          sensitivity: 'SEALED',
          thumbnailUrl: '/should-not-load.jpg',
        }}
      />,
    );
    expect(document.querySelector('img')).toBeNull();
    expect(screen.getByText('Sealed — approval required to view')).toBeInTheDocument();
  });
});

describe('TruthTag', () => {
  it('labels suggestions as "Suggested", never as fact', () => {
    wrap(<TruthTag level="suggested" />);
    expect(screen.getByText('Suggested')).toBeInTheDocument();
  });
});
