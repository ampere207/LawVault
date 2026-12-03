import type { Meta, StoryObj } from '@storybook/react-vite';
import { LedgerStatus } from './LedgerStatus';

const meta: Meta<typeof LedgerStatus> = {
  title: 'Signature/LedgerStatus',
  component: LedgerStatus,
  args: { onLedger: false },
};
export default meta;
type Story = StoryObj<typeof LedgerStatus>;

export const NotYetOnLedger: Story = {};
export const OnLedger: Story = { args: { onLedger: true } };
