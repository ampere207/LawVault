import { z } from 'zod';
import { route } from './registry';

export const LedgerStatusSchema = z
  .object({
    mode: z.enum(['fabric', 'mock']).describe('mock is for tests and offline development only.'),
    state: z.enum(['CONNECTED', 'UNAVAILABLE']),
    channel: z.string(),
    checkedAt: z.iso.datetime(),
    pendingSubmissions: z.int().describe('Outbox rows waiting to be recorded on the ledger.'),
    failedSubmissions: z.int().describe('Outbox rows the ledger refused (need attention).'),
  })
  .meta({ id: 'LedgerStatus' });

export const ledgerRoutes = {
  status: route({
    operationId: 'getLedgerStatus',
    method: 'get',
    path: '/ledger/status',
    summary:
      'Whether the API can reach the permissioned ledger right now, and the submission backlog.',
    tags: ['ledger'],
    auth: true,
    response: { status: 200, schema: LedgerStatusSchema },
    errors: ['UNAUTHENTICATED', 'MFA_REQUIRED'],
  }),
};
