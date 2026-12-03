import type { Meta, StoryObj } from '@storybook/react-vite';
import { SAMPLE_HASH_A, SAMPLE_HASH_B, SAMPLE_HASH_C } from '@/lib/fixtures';
import { HashGlyph } from './HashGlyph';

const meta: Meta<typeof HashGlyph> = {
  title: 'Signature/HashGlyph',
  component: HashGlyph,
  args: { sha256: SAMPLE_HASH_A, size: 'md', showHex: true, copyable: true },
};
export default meta;
type Story = StoryObj<typeof HashGlyph>;

export const Default: Story = {};
export const Sizes: Story = {
  render: (a) => (
    <div className="flex items-end gap-6">
      <HashGlyph {...a} size="sm" />
      <HashGlyph {...a} size="md" />
      <HashGlyph {...a} size="lg" />
    </div>
  ),
};
export const DifferentHashesLookDifferent: Story = {
  render: () => (
    <div className="flex flex-col gap-3">
      <HashGlyph sha256={SAMPLE_HASH_A} />
      <HashGlyph sha256={SAMPLE_HASH_C} />
    </div>
  ),
};
export const CompareMismatch: Story = {
  name: 'Compare (one byte differs)',
  render: () => (
    <div className="flex gap-8">
      <div className="flex flex-col gap-2">
        <span className="text-caption text-text-secondary uppercase">Registered</span>
        <HashGlyph sha256={SAMPLE_HASH_A} size="lg" compareWith={SAMPLE_HASH_B} />
      </div>
      <div className="flex flex-col gap-2">
        <span className="text-caption text-text-secondary uppercase">Presented file</span>
        <HashGlyph sha256={SAMPLE_HASH_B} size="lg" compareWith={SAMPLE_HASH_A} />
      </div>
    </div>
  ),
};
export const Missing: Story = { args: { sha256: null } };
