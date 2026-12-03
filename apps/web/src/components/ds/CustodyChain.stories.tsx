import type { Meta, StoryObj } from '@storybook/react-vite';
import { at } from '@/lib/fixtures';
import { CustodyChain, type CustodyItem } from './CustodyChain';

// Fictional personas (spec §3.3). Static in P1.0; live from the ledger in P1.4.
const ITEMS: CustodyItem[] = [
  {
    kind: 'event',
    id: '1',
    type: 'REGISTERED',
    actor: { name: 'SI Ravi Kumar', org: 'POLICE' },
    at: at('2026-03-14T08:51:10Z', 'LEDGER'),
    txId: '7c1e0b2a9f4d3e6a8b5c2d1e0f9a8b7c6d5e4f3a2b1c0d9e8f7a6b5c4d3e2f1a',
    summary: 'Captured on device LV-DEV-1a2b3c4d5e6f, hash verified on upload.',
  },
  {
    kind: 'event',
    id: '2',
    type: 'TRANSFER_INITIATED',
    actor: { name: 'Inspector Meera Rao', org: 'POLICE' },
    at: at('2026-03-14T11:02:44Z', 'LEDGER'),
    txId: 'a41f9e2c7b3d5e8f0a1b2c3d4e5f60718293a4b5c6d7e8f9a0b1c2d3e4f5a6b7',
    summary: 'To FSL Mysuru for number-plate examination.',
    correction: {
      txId: 'c0ffee2c7b3d5e8f0a1b2c3d4e5f60718293a4b5c6d7e8f9a0b1c2d3e4f5a6b7',
      reason: 'recipient lab corrected from FSL Bengaluru',
    },
  },
  { kind: 'gap', id: 'g1', between: 'between 14 Mar 2026, 16:32 IST and 15 Mar 2026, 09:05 IST' },
  {
    kind: 'event',
    id: '3',
    type: 'TRANSFER_ACCEPTED',
    actor: { name: 'Arjun Shetty', org: 'FSL' },
    at: at('2026-03-15T03:35:19Z', 'LEDGER'),
    txId: 'e9d8c7b6a5f4e3d2c1b0a9f8e7d6c5b4a3f2e1d0c9b8a7f6e5d4c3b2a1f0e9d8',
  },
  {
    kind: 'event',
    id: '4',
    type: 'COURT_ACKNOWLEDGED',
    actor: { name: 'Priya Menon', org: 'COURT' },
    at: at('2026-04-02T06:15:00Z', 'LEDGER'),
    txId: '0b1c2d3e4f5a6b7c8d9e0f1a2b3c4d5e6f7a8b9c0d1e2f3a4b5c6d7e8f9a0b1c',
  },
];

const meta: Meta<typeof CustodyChain> = {
  title: 'Signature/CustodyChain',
  component: CustodyChain,
  args: { items: ITEMS },
  decorators: [(Story) => <div className="max-w-2xl">{Story()}</div>],
};
export default meta;
export const Static: StoryObj<typeof CustodyChain> = {};
