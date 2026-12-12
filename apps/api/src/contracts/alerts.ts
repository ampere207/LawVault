// Alerts and insider-threat scoring (P4.2, spec §11.7, §13.7). Alerts are content-free notices for supervisors;
// an insider-threat alert links to an INSIDER_ACCESS anomaly with the features that made the day unusual.
import { z } from 'zod';
import { AnomalySchema } from './anomalies';
import { IdParams } from './common';
import { route } from './registry';

const AUTHED = ['UNAUTHENTICATED', 'FORBIDDEN', 'MFA_REQUIRED'];

export const AlertSeveritySchema = z
  .enum(['INFO', 'WARN', 'HIGH', 'CRITICAL'])
  .meta({ id: 'AlertSeverity' });

export const AlertKindSchema = z
  .enum([
    'INSIDER_SCORE',
    'DENY_BURST',
    'INTEGRITY_MISMATCH',
    'OBJECT_MISSING',
    'STORAGE_UNAVAILABLE',
    'APPROVAL_PENDING',
    'TRANSFER_NOT_ACCEPTED',
    'ANCHOR_FAILED',
    'LEDGER_DIVERGENCE',
    'MALWARE_DETECTED',
  ])
  .meta({ id: 'AlertKind' });

export const AlertSchema = z
  .object({
    id: z.uuid(),
    severity: AlertSeveritySchema,
    kind: AlertKindSchema,
    message: z.string().describe('Plain, content-free wording: ids, codes and counts only.'),
    caseId: z.uuid().nullable(),
    evidenceId: z.uuid().nullable(),
    evidenceCode: z.string().nullable(),
    subject: z
      .object({ id: z.uuid(), name: z.string(), roles: z.array(z.string()) })
      .nullable()
      .describe('The user whose activity raised the alert (insider and denied-request rules).'),
    anomaly: AnomalySchema.nullable().describe(
      'INSIDER_SCORE: the flag with its features and reasons, for supervisor review.',
    ),
    details: z.record(z.string(), z.unknown()),
    createdAt: z.iso.datetime(),
    ackAt: z.iso.datetime().nullable(),
    ackBy: z.string().nullable(),
    ackNote: z.string().nullable(),
  })
  .meta({ id: 'Alert' });

export const AlertListQuery = z.object({
  status: z
    .enum(['open', 'acked', 'all'])
    .optional()
    .describe('open (default): not yet acknowledged.'),
  limit: z.coerce.number().int().min(1).max(200).default(50),
});

export const AlertListSchema = z
  .object({
    items: z.array(AlertSchema),
    counts: z.object({
      open: z.number().int(),
      openHigh: z.number().int().describe('Open alerts of severity HIGH or CRITICAL.'),
    }),
  })
  .meta({ id: 'AlertList' });

export const AlertAckBody = z
  .object({ note: z.string().trim().min(3).max(1000).optional() })
  .meta({ id: 'AlertAck' });

export const InsiderRunBody = z
  .object({
    days: z.coerce
      .number()
      .int()
      .min(1)
      .max(30)
      .default(1)
      .describe('Score this many IST days, ending today.'),
  })
  .meta({ id: 'InsiderRun' });

export const InsiderRunSchema = z
  .object({
    from: z.string().describe('First IST day scored (YYYY-MM-DD).'),
    to: z.string().describe('Last IST day scored.'),
    scored: z.number().int().describe('User-days scored.'),
    flagged: z.number().int().describe('User-days above the threshold (flagged for review).'),
    alertsRaised: z.number().int(),
    denyBursts: z.number().int().describe('New "≥ 5 denied requests in 10 minutes" alerts.'),
    engine: z.string(),
    modelVersion: z.string(),
    threshold: z.number(),
  })
  .meta({ id: 'InsiderRunResult' });

export const AlertRulesRunBody = z
  .object({
    reconcile: z
      .boolean()
      .default(false)
      .describe('Also compare one batch of registered evidence with the ledger record.'),
  })
  .meta({ id: 'AlertRulesRun' });

export const AlertRulesRunSchema = z
  .object({
    approvalsPending: z.number().int().describe('New "approval pending" alerts (INFO).'),
    transfersNotAccepted: z
      .number()
      .int()
      .describe('New "custody transfer not accepted" alerts (WARN).'),
    anchorFailures: z.number().int().describe('New anchor failure alerts (WARN).'),
    ledgerRefusals: z
      .number()
      .int()
      .describe('New alerts for ledger submissions the chaincode refused (CRITICAL divergence).'),
    reconcile: z
      .object({
        checked: z.number().int(),
        diverged: z.number().int(),
        unavailable: z
          .boolean()
          .describe('The ledger did not answer: an outage, not divergence; resumes next run.'),
      })
      .nullable(),
  })
  .meta({ id: 'AlertRulesRunResult' });

export const alertRoutes = {
  list: route({
    operationId: 'listAlerts',
    method: 'get',
    path: '/alerts',
    summary:
      "Alerts for the caller, newest first: supervisors and system admins get their org's alerts, a case lead " +
      'gets the integrity, custody and divergence alerts of their cases. An alert about a user is never shown ' +
      'to that user.',
    tags: ['alerts'],
    auth: true,
    query: AlertListQuery,
    response: { status: 200, schema: AlertListSchema },
    errors: [...AUTHED],
  }),
  get: route({
    operationId: 'getAlert',
    method: 'get',
    path: '/alerts/{id}',
    summary: 'One alert, with its insider-threat flag (features and reasons) when it has one.',
    tags: ['alerts'],
    auth: true,
    params: IdParams,
    response: { status: 200, schema: AlertSchema },
    errors: [...AUTHED, 'NOT_FOUND'],
  }),
  ack: route({
    operationId: 'ackAlert',
    method: 'post',
    path: '/alerts/{id}/ack',
    summary:
      'Acknowledge an alert (once). Acknowledging does not review the insider flag behind it.',
    tags: ['alerts'],
    auth: true,
    params: IdParams,
    body: AlertAckBody,
    response: { status: 200, schema: AlertSchema },
    errors: [...AUTHED, 'NOT_FOUND', 'CONFLICT', 'VALIDATION_FAILED'],
  }),
  runRules: route({
    operationId: 'runAlertRules',
    method: 'post',
    path: '/admin/alerts/run',
    summary:
      'Apply the time and consistency alert rules now (also scheduled): approval pending, custody transfer not ' +
      'accepted, anchor failure, ledger refusals and, optionally, a ledger/Postgres reconciliation batch.',
    tags: ['alerts'],
    auth: true,
    body: AlertRulesRunBody,
    response: { status: 200, schema: AlertRulesRunSchema },
    errors: [...AUTHED, 'VALIDATION_FAILED'],
  }),
  runInsider: route({
    operationId: 'runInsiderScoring',
    method: 'post',
    path: '/admin/insider/run',
    summary:
      'Score recent user-days from the audit log with the insider-threat model and apply the alert rules now ' +
      '(also runs on a schedule). Flags are for supervisor review only.',
    tags: ['alerts'],
    auth: true,
    body: InsiderRunBody,
    response: { status: 200, schema: InsiderRunSchema },
    errors: [...AUTHED, 'VALIDATION_FAILED', 'AI_UNAVAILABLE'],
  }),
};
