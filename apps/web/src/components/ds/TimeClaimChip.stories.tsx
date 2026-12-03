import type { Meta, StoryObj } from '@storybook/react-vite';
import type { TimeSource } from '@/lib/domain';
import { at } from '@/lib/fixtures';
import { TimeClaimChip } from './TimeClaimChip';

const meta: Meta<typeof TimeClaimChip> = {
  title: 'Signature/TimeClaimChip',
  component: TimeClaimChip,
  args: { claim: at('2026-03-14T08:33:22Z', 'DEVICE', 2), compact: false },
};
export default meta;
type Story = StoryObj<typeof TimeClaimChip>;

export const Device: Story = {};
export const AllSources: Story = {
  render: () => {
    const rows: Array<[TimeSource, number | undefined]> = [
      ['DEVICE', 2],
      ['SERVER', 0],
      ['TSA', 1],
      ['LEDGER', undefined],
      ['EXIF', 3600],
      ['MANUAL', 300],
      ['EXTERNAL', 45],
    ];
    return (
      <div className="flex flex-col items-start gap-2.5">
        {rows.map(([s, u]) => (
          <TimeClaimChip key={s} claim={at('2026-03-14T08:33:22Z', s, u)} />
        ))}
      </div>
    );
  },
};
export const Compact: Story = {
  args: { compact: true, claim: at('2026-03-14T08:33:22Z', 'LEDGER') },
};
export const Missing: Story = { args: { claim: { value: null, source: 'EXIF' } } };
