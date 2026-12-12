import { z } from 'zod';
import { route } from './registry';

const Hex64 = z.string().regex(/^[0-9a-f]{64}$/);

export const AnchorNetworkSchema = z
  .enum(['POLYGON_AMOY', 'OTS', 'NOOP'])
  .describe('NOOP: development only, the root was published nowhere.')
  .meta({ id: 'AnchorNetwork' });

export const AnchorStatusSchema = z
  .enum(['PENDING', 'SUBMITTED', 'CONFIRMED', 'RECORDING', 'RECORDED', 'FAILED'])
  .describe(
    'PENDING built · SUBMITTED chain tx sent · CONFIRMED enough confirmations (or OTS calendar receipt) · ' +
      'RECORDING / RECORDED the anchor record on the LawVault ledger · FAILED needs a person.',
  )
  .meta({ id: 'AnchorStatus' });

export const AnchorSchema = z
  .object({
    id: z.uuid(),
    batchId: z.number().int(),
    merkleRoot: Hex64,
    eventCount: z.number().int(),
    fromBlock: z.number().int(),
    toBlock: z.number().int(),
    network: AnchorNetworkSchema,
    status: AnchorStatusSchema,
    txHash: z.string().nullable(),
    chainId: z.number().int().nullable(),
    contract: z.string().nullable(),
    chainBlockNumber: z.number().int().nullable(),
    explorerUrl: z.string().nullable(),
    ots: z
      .object({
        bitcoinHeight: z
          .number()
          .int()
          .nullable()
          .describe(
            'Bitcoin block height read from the upgraded receipt; null while only the calendar has it. ' +
              'LawVault does not check it against a block header: `ots verify` does.',
          ),
        checkedAt: z.iso.datetime().nullable().describe('Last time the calendars were asked.'),
      })
      .nullable()
      .describe('OpenTimestamps batches only.'),
    leafKinds: z
      .object({
        custody: z.number().int(),
        dossier: z.number().int(),
        auditBatch: z.number().int(),
      })
      .nullable()
      .describe(
        'What the leaves are: custody events, dossier hashes, audit-batch roots. In lists only.',
      ),
    attempts: z.number().int(),
    lastError: z.string().nullable(),
    ledgerTxId: z.string().nullable(),
    createdAt: z.iso.datetime(),
    submittedAt: z.iso.datetime().nullable(),
    confirmedAt: z.iso.datetime().nullable(),
    recordedAt: z.iso.datetime().nullable(),
  })
  .meta({ id: 'Anchor' });

export const AnchorListSchema = z
  .object({
    items: z.array(AnchorSchema),
    mode: z.enum(['noop', 'amoy', 'ots']),
    intervalSeconds: z.number().int(),
    unanchoredEvents: z.number().int().describe('Ledger events not yet in any batch.'),
  })
  .meta({ id: 'AnchorList' });

export const AnchorRunSchema = z
  .object({
    anchor: AnchorSchema.nullable().describe('null when there was nothing new to anchor.'),
  })
  .meta({ id: 'AnchorRun' });

export const MerkleStepSchema = z
  .object({ sibling: Hex64, position: z.enum(['left', 'right']) })
  .meta({ id: 'MerkleStep' });

export const AnchorLeafFieldsSchema = z
  .object({
    txId: z.string(),
    blockNumber: z.number().int().nullable(),
    eventType: z.string(),
    evidenceId: z.uuid(),
    seq: z.number().int(),
    sha256: Hex64.optional(),
  })
  .describe('The ledger-event fields the leaf commits to: leaf = SHA-256(JCS(fields)).')
  .meta({ id: 'AnchorLeafFields' });

/** Public, PII-free inclusion proof (spec §9.8, §15.4). */
export const PublicAnchorProofSchema = z
  .object({
    batchId: z.number().int(),
    network: AnchorNetworkSchema,
    status: AnchorStatusSchema,
    merkleRoot: Hex64,
    txHash: z.string().nullable(),
    chainId: z.number().int().nullable(),
    contract: z.string().nullable(),
    explorerUrl: z.string().nullable(),
    anchoredAt: z.iso.datetime().nullable().describe('When the chain confirmed the batch.'),
    fields: AnchorLeafFieldsSchema,
    leaf: Hex64,
    proof: z.array(MerkleStepSchema),
  })
  .meta({ id: 'PublicAnchorProof' });

export const AnchorListQuery = z.object({
  limit: z.coerce.number().int().min(1).max(200).default(50),
});
export const AnchorProofParams = z.object({
  batchId: z.coerce.number().int().min(1),
  leaf: Hex64,
});

export const AnchorOtsParams = z.object({ batchId: z.coerce.number().int().min(1) });

export const anchorRoutes = {
  list: route({
    operationId: 'listAnchors',
    method: 'get',
    path: '/anchors',
    summary: 'Public anchor batches, newest first.',
    tags: ['anchors'],
    auth: true,
    query: AnchorListQuery,
    response: { status: 200, schema: AnchorListSchema },
    errors: ['UNAUTHENTICATED', 'FORBIDDEN', 'MFA_REQUIRED'],
  }),
  run: route({
    operationId: 'runAnchor',
    method: 'post',
    path: '/admin/anchors/run',
    summary: 'Anchor now: batch the ledger events not yet anchored and publish the Merkle root.',
    tags: ['anchors'],
    auth: true,
    response: { status: 200, schema: AnchorRunSchema },
    errors: ['UNAUTHENTICATED', 'FORBIDDEN', 'MFA_REQUIRED', 'ANCHOR_BUSY'],
  }),
  proof: route({
    operationId: 'publicAnchorProof',
    method: 'get',
    path: '/public/anchors/{batchId}/proof/{leaf}',
    summary: 'Public (no login, rate-limited): inclusion proof of one leaf in an anchored batch.',
    tags: ['public'],
    auth: false,
    params: AnchorProofParams,
    response: { status: 200, schema: PublicAnchorProofSchema },
    errors: ['NOT_FOUND', 'RATE_LIMITED'],
  }),
  otsFile: route({
    operationId: 'publicAnchorOtsFile',
    method: 'get',
    path: '/public/anchors/{batchId}/ots',
    summary:
      'Public (no login, rate-limited): the OpenTimestamps receipt of a batch as a detached .ots file, for ' +
      '`ots verify -d <merkleRoot> batch-N.ots`.',
    tags: ['public'],
    auth: false,
    params: AnchorOtsParams,
    response: { status: 200, schema: null, binary: true },
    errors: ['NOT_FOUND', 'RATE_LIMITED'],
  }),
};
