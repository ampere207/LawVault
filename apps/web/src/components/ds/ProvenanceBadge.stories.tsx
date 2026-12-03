import type { Meta, StoryObj } from '@storybook/react-vite';
import { ProvenanceBadge } from './ProvenanceBadge';
import { TruthTag } from './TruthTag';
import { OrgChip } from './OrgChip';

const meta: Meta<typeof ProvenanceBadge> = {
  title: 'Signature/ProvenanceBadge',
  component: ProvenanceBadge,
  args: { provenance: { kind: 'DEVICE_SIGNED', securityLevel: 'STRONGBOX' } },
};
export default meta;
type Story = StoryObj<typeof ProvenanceBadge>;

export const DeviceSigned: Story = {};
export const AllKinds: Story = {
  render: () => (
    <div className="flex flex-col items-start gap-2.5">
      <ProvenanceBadge provenance={{ kind: 'DEVICE_SIGNED', securityLevel: 'STRONGBOX' }} />
      <ProvenanceBadge provenance={{ kind: 'DEVICE_SIGNED', securityLevel: 'TEE' }} />
      <ProvenanceBadge provenance={{ kind: 'WEB_UPLOAD' }} />
      <ProvenanceBadge provenance={{ kind: 'DERIVED', fromCode: 'LV-EV-2026-000123' }} />
      <ProvenanceBadge provenance={{ kind: 'IMPORTED' }} />
    </div>
  ),
};
export const TruthLevels: Story = {
  name: 'Truth tags & org chips',
  render: () => (
    <div className="flex flex-col gap-4">
      <div className="flex flex-wrap gap-2">
        <TruthTag level="observed" />
        <TruthTag level="suggested" />
        <TruthTag level="confirmed" />
        <TruthTag level="rejected" />
        <TruthTag level="missing" />
      </div>
      <div className="flex gap-2">
        <OrgChip org="POLICE" />
        <OrgChip org="FSL" />
        <OrgChip org="COURT" />
      </div>
    </div>
  ),
};
