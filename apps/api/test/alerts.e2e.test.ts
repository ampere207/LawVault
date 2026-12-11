// P4.2 acceptance (API side, spec §11.7, §13.7): denied-request bursts and insider-threat flags become alerts for
// supervisors and admins; the flagged user never sees or reviews their own alert; a flag is reviewed by another
// supervisor with a note; an alert is acknowledged once and never deleted; the AI service receives numeric
// features under opaque keys only. The AI model is faked here (pytest covers the Isolation Forest).
import { afterAll, beforeAll, describe, expect, it, vi } from 'vitest';
import { InsiderScorer, type ScoreResult } from '../src/modules/alerts/insider-scorer';
import { required, signIn, startEnv, type TestEnv } from './support/env';

let env: TestEnv;
const tokens: Record<string, string> = {};
const ids: Record<string, string> = {};
let n = 0;
let sent: {
  rows: { key: string; day: string; features: Record<string, number> }[];
  body: string;
}[] = [];

const call = (who: string, method: 'GET' | 'POST', path: string, payload?: unknown) =>
  env.app.inject({
    method,
    url: `/api/v1${path}`,
    headers: {
      authorization: `Bearer ${required(tokens[who], who)}`,
      ...(method === 'POST' ? { 'idempotency-key': `al-${Date.now()}-${n++}` } : {}),
    },
    ...(payload === undefined ? {} : { payload: payload as Record<string, unknown> }),
  });

/** Fake model: flags every row whose user-day has ≥ 3 evidence views or ≥ 5 denies, with reasons. */
function fakeScorer() {
  vi.spyOn(env.app.get(InsiderScorer), 'score').mockImplementation(async (rows, history) => {
    sent.push({ rows, body: JSON.stringify({ rows, history }) });
    const res: ScoreResult = {
      engine: 'insider-iforest',
      modelVersion: 'insider-iforest-test',
      threshold: 0.6,
      trainedOn: { synthetic: 4000, history: history.length },
      limitations: 'Screening signal for supervisor review, not a finding of misconduct.',
      results: rows.map((r) => {
        const flagged = r.features.views >= 3 || r.features.denies >= 5;
        return {
          key: r.key,
          day: r.day,
          score: flagged ? 0.8 : 0.4,
          flagged,
          reasons: flagged
            ? [
                {
                  feature: 'views',
                  label: 'evidence items viewed',
                  value: r.features.views,
                  typical: 2,
                  deviation: 3,
                },
              ]
            : [],
        };
      }),
    };
    return res;
  });
}

beforeAll(async () => {
  env = await startEnv();
  for (const u of [
    'kavya.supervisor',
    'meera.investigator',
    'ravi.officer',
    'suresh.admin',
    'priya.court',
  ]) {
    tokens[u] = (await signIn(env, u)).accessToken;
    ids[u] = (await env.db.user.findUniqueOrThrow({ where: { username: u } })).id;
  }
  fakeScorer();
}, 180_000);

afterAll(async () => {
  await env?.stop();
});

describe('alerts', () => {
  let caseId = '';

  it('only supervisors and system admins can run scoring; an investigator lists only alerts addressed to them', async () => {
    for (const u of ['meera.investigator', 'ravi.officer', 'priya.court'])
      expect((await call(u, 'POST', '/admin/insider/run', { days: 1 })).statusCode).toBe(403);
    for (const u of ['ravi.officer', 'priya.court'])
      expect((await call(u, 'GET', '/alerts')).statusCode).toBe(403);
    // Case leads receive integrity, custody and divergence alerts for their cases (spec §11.7); none exist yet.
    const lead = await call('meera.investigator', 'GET', '/alerts?status=all');
    expect(lead.statusCode).toBe(200);
    expect(lead.json()).toMatchObject({ items: [], counts: { open: 0 } });
    expect((await call('kavya.supervisor', 'GET', '/alerts')).statusCode).toBe(200);
    expect((await call('suresh.admin', 'GET', '/alerts')).statusCode).toBe(200);
  });

  it('≥ 5 denied requests in 10 minutes raise one HIGH alert, not shown to that user', async () => {
    const c = await call('meera.investigator', 'POST', '/cases', {
      title: 'Alerts case',
      policeStation: 'Cubbon Park PS',
      offenceSections: ['BNS 303(2)'],
    });
    caseId = (c.json() as { id: string }).id;
    // Kavya (supervisor) is not a member: each evidence listing is denied and audited.
    for (let i = 0; i < 6; i++)
      expect((await call('kavya.supervisor', 'GET', `/cases/${caseId}/evidence`)).statusCode).toBe(
        403,
      );
    const run = await call('suresh.admin', 'POST', '/admin/insider/run', { days: 1 });
    expect(run.statusCode, run.body).toBe(200);
    expect(run.json()).toMatchObject({ denyBursts: 1 });
    // Same burst again: no duplicate.
    expect((await call('suresh.admin', 'POST', '/admin/insider/run', {})).json()).toMatchObject({
      denyBursts: 0,
    });
    const admin = (await call('suresh.admin', 'GET', '/alerts')).json() as {
      items: { kind: string; severity: string; subject: { id: string } | null; message: string }[];
    };
    const burst = admin.items.filter((a) => a.kind === 'DENY_BURST');
    expect(burst).toHaveLength(1);
    expect(burst[0]).toMatchObject({ severity: 'HIGH', subject: { id: ids['kavya.supervisor'] } });
    expect(burst[0]?.message).toMatch(/^6 denied requests within 10 minutes/);
    const own = (await call('kavya.supervisor', 'GET', '/alerts?status=all')).json() as {
      items: { kind: string }[];
    };
    expect(own.items.filter((a) => a.kind === 'DENY_BURST')).toHaveLength(0);
  });

  it('the insider model sees opaque keys and numbers only; a flag becomes an anomaly + HIGH alert', async () => {
    // Meera views her case's evidence list and items repeatedly (fake model flags ≥ 3 views).
    const ev = await env.db.case.findUniqueOrThrow({ where: { id: caseId } });
    expect(ev).toBeTruthy();
    for (let i = 0; i < 3; i++) await call('meera.investigator', 'GET', `/cases/${caseId}`);
    // No evidence exists yet: give the fake model a views signal by denying Ravi 5 times too.
    for (let i = 0; i < 5; i++)
      expect((await call('ravi.officer', 'GET', `/cases/${caseId}/evidence`)).statusCode).toBe(403);
    sent = [];
    const run = await call('kavya.supervisor', 'POST', '/admin/insider/run', { days: 1 });
    expect(run.statusCode, run.body).toBe(200);
    expect(run.json()).toMatchObject({ modelVersion: 'insider-iforest-test', threshold: 0.6 });
    const body = required(sent[0], 'scorer call').body;
    for (const u of Object.keys(ids)) {
      expect(body).not.toContain(ids[u]);
      expect(body).not.toContain(u);
    }
    expect(body).not.toContain(caseId);
    expect(sent[0]?.rows.every((r) => /^r\d+$/.test(r.key))).toBe(true);

    const flags = await env.db.anomaly.findMany({ where: { kind: 'INSIDER_ACCESS' } });
    const flaggedUsers = new Set(flags.map((f) => f.userId));
    expect(flaggedUsers.has(ids['ravi.officer'] ?? '')).toBe(true);
    expect(flaggedUsers.has(ids['kavya.supervisor'] ?? '')).toBe(true);
    for (const f of flags) {
      expect(f).toMatchObject({ caseId: null, evidenceId: null, status: 'OPEN' });
      expect(f.summary).toMatch(/flagged for supervisor review/);
      expect(f.summary).not.toMatch(/guilty|proven|malicious/i);
    }
    // Re-running the same day does not duplicate flags or alerts.
    const again = (await call('suresh.admin', 'POST', '/admin/insider/run', { days: 1 })).json();
    expect(again).toMatchObject({ alertsRaised: 0 });
    expect(await env.db.anomaly.count({ where: { kind: 'INSIDER_ACCESS' } })).toBe(flags.length);
  });

  it('a supervisor never sees their own insider alert; the admin does', async () => {
    const mine = (await call('kavya.supervisor', 'GET', '/alerts?status=all')).json() as {
      items: { subject: { id: string } | null }[];
    };
    expect(mine.items.some((a) => a.subject?.id === ids['kavya.supervisor'])).toBe(false);
    const all = (await call('suresh.admin', 'GET', '/alerts?status=all')).json() as {
      items: { kind: string; subject: { id: string } | null }[];
    };
    expect(
      all.items.some(
        (a) => a.kind === 'INSIDER_SCORE' && a.subject?.id === ids['kavya.supervisor'],
      ),
    ).toBe(true);
  });

  it('flags are reviewed by another supervisor with a note: never by the flagged user or an admin', async () => {
    const all = (await call('suresh.admin', 'GET', '/alerts')).json() as {
      items: {
        id: string;
        kind: string;
        subject: { id: string } | null;
        anomaly: { id: string; details: { reasons: unknown[] }; limitations: string } | null;
      }[];
    };
    const ravi = all.items.find(
      (a) => a.kind === 'INSIDER_SCORE' && a.subject?.id === ids['ravi.officer'],
    );
    const kavya = all.items.find(
      (a) => a.kind === 'INSIDER_SCORE' && a.subject?.id === ids['kavya.supervisor'],
    );
    expect(ravi?.anomaly?.details.reasons.length).toBeGreaterThan(0);
    expect(ravi?.anomaly?.limitations).toMatch(/not a finding of misconduct/);
    const self = await call('kavya.supervisor', 'POST', `/anomalies/${kavya?.anomaly?.id}/review`, {
      decision: 'DISMISS',
      note: 'my own work',
    });
    expect(self.statusCode).toBe(403);
    expect(self.json().detail).toBe('SELF_REVIEW_FORBIDDEN');
    const admin = await call('suresh.admin', 'POST', `/anomalies/${ravi?.anomaly?.id}/review`, {
      decision: 'DISMISS',
      note: 'admins do not review',
    });
    expect(admin.statusCode).toBe(403);
    const ok = await call('kavya.supervisor', 'POST', `/anomalies/${ravi?.anomaly?.id}/review`, {
      decision: 'ESCALATE',
      note: 'Talk to the officer about the denied requests',
    });
    expect(ok.statusCode, ok.body).toBe(200);
    expect(ok.json()).toMatchObject({ status: 'ESCALATED', reviewedBy: expect.any(String) });
    const denied = await env.db.auditEvent.findFirst({
      where: { action: 'insider.review', result: 'DENY', actorUserId: ids['kavya.supervisor'] },
    });
    expect(denied?.reason).toBe('SELF_REVIEW_FORBIDDEN');
  });

  it('an alert is acknowledged once, audited, and can never be edited or deleted', async () => {
    const list = (await call('kavya.supervisor', 'GET', '/alerts')).json() as {
      items: { id: string }[];
      counts: { open: number; openHigh: number };
    };
    const id = required(list.items[0], 'an alert').id;
    expect(list.counts.open).toBeGreaterThan(0);
    const ack = await call('kavya.supervisor', 'POST', `/alerts/${id}/ack`, { note: 'Seen' });
    expect(ack.statusCode, ack.body).toBe(200);
    expect(ack.json()).toMatchObject({ ackBy: expect.any(String), ackNote: 'Seen' });
    expect((await call('kavya.supervisor', 'POST', `/alerts/${id}/ack`, {})).statusCode).toBe(409);
    const after = (await call('kavya.supervisor', 'GET', '/alerts')).json() as {
      counts: { open: number };
    };
    expect(after.counts.open).toBe(list.counts.open - 1);
    expect(await env.db.auditEvent.count({ where: { action: 'alert.ack', resourceId: id } })).toBe(
      1,
    );
    await expect(env.db.alert.delete({ where: { id } })).rejects.toThrow();
    await expect(
      env.db.alert.update({ where: { id }, data: { message: 'edited' } }),
    ).rejects.toThrow();
    // Another user's view of a hidden alert is a 404, not a leak.
    const kavyaAlert = (
      await env.db.alert.findFirstOrThrow({ where: { subjectUserId: ids['kavya.supervisor'] } })
    ).id;
    expect((await call('kavya.supervisor', 'GET', `/alerts/${kavyaAlert}`)).statusCode).toBe(404);
    expect(
      (await call('kavya.supervisor', 'POST', `/alerts/${kavyaAlert}/ack`, {})).statusCode,
    ).toBe(404);
  });
});
