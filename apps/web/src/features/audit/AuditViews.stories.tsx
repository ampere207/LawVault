import type { Meta, StoryObj } from '@storybook/react-vite';
import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import { ApprovalPoliciesTable } from '@/features/admin/ApprovalPoliciesPanel';
import { OtsState } from '@/features/anchors/AnchorsPanel';
import { BatchVerifyResult } from './AuditBatchesPanel';

const meta: Meta = { title: 'Governance/Audit and anchoring views' };
export default meta;

const batch = {
  id: '0193a1b2-0000-7000-8000-0000000000b1',
  number: 4,
  fromSeq: '1501',
  toSeq: '2000',
  eventCount: 500,
  merkleRoot: 'b'.repeat(64),
  status: 'RECORDED' as const,
  ledgerTxId: 'ledger-tx-4',
  lastError: null,
  createdAt: '2026-12-12T18:00:00Z',
  recordedAt: '2026-12-12T18:00:03Z',
};
const ok = {
  batch,
  eventsFound: 500,
  recomputedRoot: batch.merkleRoot,
  rootMatches: true,
  chain: { valid: true, firstBrokenSeq: null },
  ledger: { state: 'MATCHES' as const, merkleRoot: batch.merkleRoot },
  valid: true,
};

export const BatchVerified: StoryObj = { render: () => <BatchVerifyResult report={ok} /> };
export const BatchLedgerUnavailable: StoryObj = {
  render: () => (
    <BatchVerifyResult
      report={{ ...ok, valid: false, ledger: { state: 'UNAVAILABLE', merkleRoot: null } }}
    />
  ),
};
export const BatchChainBroken: StoryObj = {
  render: () => (
    <BatchVerifyResult
      report={{ ...ok, valid: false, chain: { valid: false, firstBrokenSeq: '1777' } }}
    />
  ),
};

export const OtsBitcoin: StoryObj = {
  render: () => (
    <OtsState batchId={3} ots={{ bitcoinHeight: 979325, checkedAt: '2026-12-12T18:40:42Z' }} />
  ),
};
export const OtsCalendarOnly: StoryObj = {
  render: () => <OtsState batchId={9} ots={{ bitcoinHeight: null, checkedAt: null }} />,
};

const policy = (
  kind: 'TRANSFER' | 'DISPOSITION' | 'SEALED_ACCESS',
  n: number,
  ttl: number,
  by: boolean,
) => ({
  kind,
  requiredApprovers: n,
  ttlHours: ttl,
  minimumApprovers: 1,
  updatedAt: '2026-12-12T10:00:00Z',
  updatedBy: by
    ? {
        id: '0193a1b2-0000-7000-8000-000000000001',
        name: 'Suresh Kumar',
        username: 'suresh.admin',
        org: 'POLICE' as const,
      }
    : null,
});
const policies = [
  policy('TRANSFER', 2, 24, true),
  policy('DISPOSITION', 2, 72, false),
  policy('SEALED_ACCESS', 1, 12, false),
];

export const PoliciesEditable: StoryObj = {
  render: () => (
    <QueryClientProvider client={new QueryClient()}>
      <ApprovalPoliciesTable items={policies} canEdit maxApprovers={5} maxTtlHours={72} />
    </QueryClientProvider>
  ),
};
export const PoliciesReadOnly: StoryObj = {
  render: () => (
    <QueryClientProvider client={new QueryClient()}>
      <ApprovalPoliciesTable items={policies} canEdit={false} maxApprovers={5} maxTtlHours={72} />
    </QueryClientProvider>
  ),
};
