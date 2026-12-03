import type { Meta, StoryObj } from '@storybook/react-vite';
import { SAMPLE_HASH_A, SAMPLE_HASH_B, SAMPLE_HASH_C, at } from '@/lib/fixtures';
import { EvidenceCard, type EvidenceSummary } from './EvidenceCard';

// Fictional sample items (spec §23.4 demo case). Storybook only.
const CCTV: EvidenceSummary = {
  code: 'LV-EV-2026-000123',
  title: 'Toll plaza CCTV, lane 3 — 14:00–14:20',
  mediaType: 'VIDEO',
  sha256: SAMPLE_HASH_A,
  integrity: 'VERIFIED',
  provenance: { kind: 'DEVICE_SIGNED', securityLevel: 'STRONGBOX' },
  capturedAt: at('2026-03-14T08:33:22Z', 'DEVICE', 2),
  holderOrg: 'FSL',
  sensitivity: 'NORMAL',
};
const PHOTO: EvidenceSummary = {
  code: 'LV-EV-2026-000124',
  title: 'Witness phone photo — skid marks',
  mediaType: 'IMAGE',
  sha256: SAMPLE_HASH_B,
  integrity: 'MISMATCH',
  provenance: { kind: 'WEB_UPLOAD' },
  capturedAt: { value: null, source: 'EXIF' },
  holderOrg: 'POLICE',
  sensitivity: 'RESTRICTED',
};
const CALL: EvidenceSummary = {
  code: 'LV-EV-2026-000125',
  title: '112 call audio — first report',
  mediaType: 'AUDIO',
  sha256: SAMPLE_HASH_C,
  integrity: 'PENDING',
  provenance: { kind: 'IMPORTED' },
  capturedAt: at('2026-03-14T08:41:05Z', 'EXTERNAL', 45),
  holderOrg: 'POLICE',
  sensitivity: 'SEALED',
};
const KEYFRAME: EvidenceSummary = {
  code: 'LV-EV-2026-000123-D01',
  title: 'Keyframe 00:12:41 — number plate',
  mediaType: 'IMAGE',
  sha256: SAMPLE_HASH_C,
  integrity: 'UNAVAILABLE',
  provenance: { kind: 'DERIVED', fromCode: 'LV-EV-2026-000123' },
  capturedAt: at('2026-03-15T05:10:00Z', 'SERVER', 0),
  holderOrg: 'COURT',
  sensitivity: 'NORMAL',
};
const ITEMS = [CCTV, PHOTO, CALL, KEYFRAME];

const meta: Meta<typeof EvidenceCard> = {
  title: 'Signature/EvidenceCard',
  component: EvidenceCard,
  args: { evidence: CCTV, variant: 'grid' },
};
export default meta;
type Story = StoryObj<typeof EvidenceCard>;

export const Grid: Story = {};
export const Sealed: Story = { args: { evidence: CALL } };
export const Mismatch: Story = { args: { evidence: PHOTO } };
export const GridGallery: Story = {
  parameters: { layout: 'fullscreen' },
  render: () => (
    <div className="flex flex-wrap gap-5 p-2">
      {ITEMS.map((e) => (
        <EvidenceCard key={e.code} evidence={e} />
      ))}
    </div>
  ),
};
export const List: Story = {
  parameters: { layout: 'fullscreen' },
  render: () => (
    <div className="flex min-w-[1100px] flex-col gap-2 p-2">
      {ITEMS.map((e) => (
        <EvidenceCard key={e.code} evidence={e} variant="list" />
      ))}
    </div>
  ),
};
