import type { Meta, StoryObj } from '@storybook/react-vite';
import { LedgerReceipt } from './LedgerReceipt';

const meta = {
  title: 'Signature/LedgerReceipt',
  component: LedgerReceipt,
  args: {
    txId: '6427ec5c9b64a1f0e2d3c4b5a69788f7e6d5c4b3a2f1e0d9c8b7a6f5e4d3c2b1',
    blockNumber: '10',
    org: 'FSL',
    label: 'Transfer accepted',
  },
  decorators: [(Story) => <div className="w-96 p-4">{Story()}</div>],
} satisfies Meta<typeof LedgerReceipt>;
export default meta;
type Story = StoryObj<typeof meta>;

export const Committed: Story = {};
export const BlockNotReported: Story = {
  args: { blockNumber: null, org: 'POLICE', label: 'Registered' },
};
