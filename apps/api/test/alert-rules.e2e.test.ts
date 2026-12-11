// Spec §11.7 time and consistency rules: approval pending > 24 h (INFO), custody transfer not accepted > 48 h
// (WARN, also to the case lead), anchor failure (WARN), ledger/Postgres divergence (CRITICAL, also to the case
// lead). Each condition alerts once; a down ledger is an outage, never divergence; a case lead sees only the alerts
// addressed to them. Rules run as of a later instant instead of waiting (custody and approvals are append-only).
import { createHash, randomBytes, randomUUID } from 'node:crypto';
import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { AlertRulesService } from '../src/modules/alerts/alert-rules.service';
import { IngestService } from '../src/modules/evidence/ingest.service';
import { LedgerService } from '../src/modules/ledger/ledger.service';
import type { MockLedger } from '../src/modules/ledger/mock-ledger';
import { LedgerPort } from '../src/modules/ledger/ports';
import { required, signIn, startEnv, type TestEnv } from './support/env';

let env: TestEnv;
const tokens: Record<string, string> = {};
const ids: Record<string, string> = {};
let n = 0;
const HOUR = 3_600_000;
const sha = (b: Buffer) => createHash('sha256').update(b).digest('hex');

const call = (who: string, method: 'GET' | 'POST', path: string, payload?: unknown) =>
  env.app.inject({
    method,
    url: `/api/v1${path}`,
    headers: {
      authorization: `Bearer ${required(tokens[who], who)}`,
      ...(method === 'POST' ? { 'idempotency-key': `ar-${Date.now()}-${n++}` } : {}),
    },
    ...(payload === undefined ? {} : { payload: payload as Record<string, unknown> }),
  });

const rules = () => env.app.get(AlertRulesService);
const later = (hours: number) => new Date(Date.now() + hours * HOUR);

type AlertView = {
  id: string;
  kind: string;
  severity: string;
  evidenceId: string | null;
  message: string;
  details: Record<string, unknown>;
};
async function alerts(who: string): Promise<AlertView[]> {
  const r = await call(who, 'GET', '/alerts?status=all&limit=200');
  expect(r.statusCode, r.body).toBe(200);
  return (r.json() as { items: AlertView[] }).items;
}

async function evidence(caseId: string) {
  const bytes = randomBytes(1_200);
  const init = await call('meera.investigator', 'POST', `/cases/${caseId}/uploads`, {
    filename: 'photo.jpg',
    mimeType: 'image/jpeg',
    sizeBytes: bytes.length,
    sha256: sha(bytes),
    title: 'Scene photo',
  });
  expect(init.statusCode, init.body).toBe(201);
  const up = init.json() as { id: string };
  const patch = await env.app.inject({
    method: 'PATCH',
    url: `/api/v1/uploads/tus/${up.id}`,
    headers: {
      authorization: `Bearer ${required(tokens['meera.investigator'], 'meera')}`,
      'tus-resumable': '1.0.0',
      'content-type': 'application/offset+octet-stream',
      'upload-offset': '0',
    },
    payload: bytes,
  });
  expect(patch.statusCode, patch.body).toBe(204);
  await env.app.get(IngestService).idle();
  await env.app.get(LedgerService).drain();
  const done = (await call('meera.investigator', 'GET', `/uploads/${up.id}`)).json() as {
    evidenceId: string | null;
  };
  return required(done.evidenceId, 'evidenceId');
}

async function requestApproval(evidenceId: string, toOrg = 'FSL') {
  const r = await call('meera.investigator', 'POST', '/approvals', {
    kind: 'TRANSFER',
    evidenceId,
    toOrg,
    reason: 'Needed for the investigation',
  });
  expect(r.statusCode, r.body).toBe(201);
  return (r.json() as { approval: { id: string } }).approval.id;
}

async function transfer(evidenceId: string) {
  const a = await requestApproval(evidenceId);
  const d = await call('kavya.supervisor', 'POST', `/approvals/${a}/decide`, {
    decision: 'APPROVE',
  });
  expect(d.statusCode, d.body).toBe(200);
  const t = await call('meera.investigator', 'POST', `/evidence/${evidenceId}/custody/transfers`, {
    toOrg: 'FSL',
    toUserId: ids['arjun.analyst'],
    reason: 'Send for examination',
  });
  expect(t.statusCode, t.body).toBe(200);
}

let caseId = '';

beforeAll(async () => {
  env = await startEnv();
  for (const u of [
    'meera.investigator',
    'kavya.supervisor',
    'suresh.admin',
    'ravi.officer',
    'arjun.analyst',
    'priya.court',
  ]) {
    tokens[u] = (await signIn(env, u)).accessToken;
    ids[u] = (await env.db.user.findUniqueOrThrow({ where: { username: u } })).id;
  }
  const c = await call('meera.investigator', 'POST', '/cases', {
    title: 'Alert rules case',
    policeStation: 'Jayanagar PS',
    offenceSections: ['BNS 303(2)'],
  });
  expect(c.statusCode, c.body).toBe(201);
  caseId = (c.json() as { id: string }).id;
}, 300_000);

afterAll(async () => env?.stop());

describe('alert rules (spec §11.7)', () => {
  it('only supervisors and system admins run the rules; officers and the court see no alerts', async () => {
    for (const u of ['meera.investigator', 'ravi.officer', 'arjun.analyst', 'priya.court'])
      expect((await call(u, 'POST', '/admin/alerts/run', {})).statusCode).toBe(403);
    for (const u of ['ravi.officer', 'arjun.analyst', 'priya.court'])
      expect((await call(u, 'GET', '/alerts')).statusCode).toBe(403);
    const run = await call('kavya.supervisor', 'POST', '/admin/alerts/run', { reconcile: true });
    expect(run.statusCode, run.body).toBe(200);
    expect(run.json()).toMatchObject({ reconcile: { diverged: 0, unavailable: false } });
    const audit = await env.db.auditEvent.findFirst({
      where: { action: 'alert.rules.run', actorUserId: ids['kavya.supervisor'] },
    });
    expect(audit?.result).toBe('ALLOW');
  });

  it('an approval pending more than 24 h raises one INFO alert for the requesting org’s supervisors', async () => {
    const ev = await evidence(caseId);
    const approvalId = await requestApproval(ev);
    expect((await rules().run(later(23), false)).approvalsPending).toBe(0);
    expect((await rules().run(later(25), false)).approvalsPending).toBe(1);
    expect((await rules().run(later(26), false)).approvalsPending).toBe(0);

    const a = (await alerts('kavya.supervisor')).filter((x) => x.kind === 'APPROVAL_PENDING');
    expect(a).toHaveLength(1);
    expect(a[0]).toMatchObject({
      severity: 'INFO',
      evidenceId: ev,
      details: { approvalId, approvalKind: 'TRANSFER', thresholdHours: 24 },
    });
    // Not addressed to the case lead, and not to another org.
    expect((await alerts('meera.investigator')).some((x) => x.kind === 'APPROVAL_PENDING')).toBe(
      false,
    );
    // A decided approval is not pending.
    const d = await call('kavya.supervisor', 'POST', `/approvals/${approvalId}/decide`, {
      decision: 'REJECT',
      note: 'Not needed yet',
    });
    expect(d.statusCode, d.body).toBe(200);
  });

  it('a transfer not accepted within 48 h raises one WARN alert, also to the case lead', async () => {
    const pending = await evidence(caseId);
    await transfer(pending);
    const accepted = await evidence(caseId);
    await transfer(accepted);
    const acc = await call(
      'arjun.analyst',
      'POST',
      `/evidence/${accepted}/custody/transfers/2/accept`,
      {},
    );
    expect(acc.statusCode, acc.body).toBe(200);

    expect((await rules().run(later(47), false)).transfersNotAccepted).toBe(0);
    expect((await rules().run(later(49), false)).transfersNotAccepted).toBe(1);
    expect((await rules().run(later(50), false)).transfersNotAccepted).toBe(0);

    const sup = (await alerts('kavya.supervisor')).filter(
      (x) => x.kind === 'TRANSFER_NOT_ACCEPTED',
    );
    expect(sup).toHaveLength(1);
    expect(sup[0]).toMatchObject({
      severity: 'WARN',
      evidenceId: pending,
      details: { seq: 2, toOrg: 'FSL', thresholdHours: 48 },
    });
    // The lead (an investigator) gets it and can acknowledge it; nothing for the accepted item.
    const lead = (await alerts('meera.investigator')).filter(
      (x) => x.kind === 'TRANSFER_NOT_ACCEPTED',
    );
    expect(lead.map((x) => x.evidenceId)).toEqual([pending]);
    const ack = await call('meera.investigator', 'POST', `/alerts/${lead[0]?.id}/ack`, {
      note: 'Chasing FSL',
    });
    expect(ack.statusCode, ack.body).toBe(200);
  });

  it('a failed or stalled anchor batch raises one WARN alert', async () => {
    const base = {
      merkleRoot: 'ab'.repeat(32),
      eventCount: 3,
      fromBlock: 1n,
      toBlock: 2n,
      network: 'POLYGON_AMOY' as const,
    };
    await env.db.anchor.create({
      data: { ...base, id: randomUUID(), batchId: 9001, status: 'FAILED', lastError: 'reverted' },
    });
    await env.db.anchor.create({
      data: { ...base, id: randomUUID(), batchId: 9002, status: 'SUBMITTED', attempts: 12 },
    });
    expect((await rules().run(new Date(), false)).anchorFailures).toBe(2);
    expect((await rules().run(new Date(), false)).anchorFailures).toBe(0);
    const a = (await alerts('suresh.admin')).filter((x) => x.kind === 'ANCHOR_FAILED');
    expect(a.map((x) => x.details['batchId']).sort()).toEqual([9001, 9002]);
    expect(a.every((x) => x.severity === 'WARN')).toBe(true);
  });

  it('ledger/Postgres divergence is CRITICAL and goes to the case lead; a down ledger is not divergence', async () => {
    const ev = await evidence(caseId);
    const ledger = env.app.get<MockLedger>(LedgerPort);

    // Outage: nothing is checked past the first item and nothing is alerted.
    ledger.down = true;
    try {
      expect(await rules().reconcile(5000)).toMatchObject({ unavailable: true, diverged: 0 });
    } finally {
      ledger.down = false;
    }

    // A compromised DBA rewrites the registered hash in Postgres.
    const original = (await env.db.evidence.findUniqueOrThrow({ where: { id: ev } })).sha256;
    await env.db.evidence.update({ where: { id: ev }, data: { sha256: 'f'.repeat(64) } });
    try {
      const r1 = await rules().reconcile(5000);
      expect(r1).toMatchObject({ diverged: 1, unavailable: false });
      expect(r1.checked).toBeGreaterThan(1);
      expect((await rules().reconcile(5000)).diverged).toBe(1); // still diverged, but not re-alerted
    } finally {
      await env.db.evidence.update({ where: { id: ev }, data: { sha256: original } });
    }
    const lead = (await alerts('meera.investigator')).filter((x) => x.kind === 'LEDGER_DIVERGENCE');
    expect(lead).toHaveLength(1);
    expect(lead[0]).toMatchObject({
      severity: 'CRITICAL',
      evidenceId: ev,
      details: { field: 'sha256', ledgerRecord: 'DIFFERS' },
    });
    expect(lead[0]?.message).not.toContain(original);
    expect(
      (await alerts('suresh.admin')).filter((x) => x.kind === 'LEDGER_DIVERGENCE'),
    ).toHaveLength(1);
  });

  it('a ledger submission the chaincode refused is reported as divergence, with its code only', async () => {
    const ev = await evidence(caseId);
    await env.db.ledgerOutbox.create({
      data: {
        id: randomUUID(),
        org: 'POLICE',
        fn: 'RecordIntegrity',
        evidenceId: ev,
        payload: {},
        state: 'FAILED',
        lastError: 'BAD_STATE: payload text that must not be copied',
      },
    });
    expect((await rules().run(new Date(), false)).ledgerRefusals).toBe(1);
    expect((await rules().run(new Date(), false)).ledgerRefusals).toBe(0);
    const a = (await alerts('meera.investigator')).filter(
      (x) => x.kind === 'LEDGER_DIVERGENCE' && x.evidenceId === ev,
    );
    expect(a).toHaveLength(1);
    expect(a[0]).toMatchObject({ severity: 'CRITICAL', details: { code: 'BAD_STATE' } });
    expect(JSON.stringify(a[0])).not.toContain('payload text');
  });
});
