// P3.2 acceptance: a task dropped on the map and assigned reaches the officer's own list; completion links evidence;
// items with no location are listed, never placed, and never blocked; implausible travel is flagged for review.
import { createHash, randomBytes } from 'node:crypto';
import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { IngestService } from '../src/modules/evidence/ingest.service';
import { LedgerService } from '../src/modules/ledger/ledger.service';
import { required, signIn, startEnv, type TestEnv } from './support/env';

let env: TestEnv;
const tokens: Record<string, string> = {};
let n = 0;

function call(who: string, method: 'GET' | 'POST' | 'PATCH', path: string, payload?: unknown) {
  return env.app.inject({
    method,
    url: `/api/v1${path}`,
    headers: {
      authorization: `Bearer ${required(tokens[who], who)}`,
      ...(method === 'POST' ? { 'idempotency-key': `tasks-${Date.now()}-${n++}` } : {}),
    },
    ...(payload === undefined ? {} : { payload: payload as Record<string, unknown> }),
  });
}

const userId = async (username: string) =>
  (await env.db.user.findUniqueOrThrow({ where: { username } })).id;

async function upload(caseId: string) {
  const bytes = randomBytes(2048);
  const init = await call('meera.investigator', 'POST', `/cases/${caseId}/uploads`, {
    filename: 'scene.jpg',
    mimeType: 'image/jpeg',
    sizeBytes: bytes.length,
    sha256: createHash('sha256').update(bytes).digest('hex'),
    title: 'Scene photo',
  });
  expect(init.statusCode, init.body).toBe(201);
  const id = (init.json() as { id: string }).id;
  const p = await env.app.inject({
    method: 'PATCH',
    url: `/api/v1/uploads/tus/${id}`,
    headers: {
      authorization: `Bearer ${required(tokens['meera.investigator'], 'meera')}`,
      'tus-resumable': '1.0.0',
      'content-type': 'application/offset+octet-stream',
      'upload-offset': '0',
    },
    payload: bytes,
  });
  expect(p.statusCode, p.body).toBe(204);
  await env.app.get(IngestService).idle();
  await env.app.get(LedgerService).drain();
  const done = (await call('meera.investigator', 'GET', `/uploads/${id}`)).json() as {
    evidenceId: string;
  };
  return done.evidenceId;
}

beforeAll(async () => {
  env = await startEnv();
  for (const u of ['meera.investigator', 'ravi.officer', 'arjun.analyst', 'kavya.supervisor'])
    tokens[u] = (await signIn(env, u)).accessToken;
}, 300_000);
afterAll(async () => env?.stop());

describe('map and tasking (P3.2)', () => {
  it('assigns a task to an officer, who sees it in their list and completes it with evidence', async () => {
    const c = (
      await call('meera.investigator', 'POST', '/cases', {
        title: 'Chain snatching, Saraswathipuram',
        policeStation: 'Saraswathipuram PS',
        offenceSections: [],
      })
    ).json() as { id: string };
    const ravi = await userId('ravi.officer');
    const spot = { title: 'Canvass shops near the bus stop', lat: 12.3101, lon: 76.6312 };

    // Assignee must be on the case first.
    const early = await call('meera.investigator', 'POST', `/cases/${c.id}/tasks`, {
      ...spot,
      assigneeId: ravi,
    });
    expect(early.statusCode).toBe(409);
    expect(early.json().code).toBe('ASSIGNEE_NOT_MEMBER');
    await call('meera.investigator', 'POST', `/cases/${c.id}/members`, {
      userId: ravi,
      caseRole: 'MEMBER',
    });

    const due = new Date(Date.now() + 3_600_000).toISOString();
    const t = await call('meera.investigator', 'POST', `/cases/${c.id}/tasks`, {
      ...spot,
      radiusM: 150,
      assigneeId: ravi,
      dueAt: due,
    });
    expect(t.statusCode, t.body).toBe(201);
    const task = t.json() as { id: string; status: string; can: { manage: boolean } };
    expect(task).toMatchObject({ status: 'OPEN', can: { manage: true } });

    // Officers cannot plan tasks; outsiders cannot see them.
    expect((await call('ravi.officer', 'POST', `/cases/${c.id}/tasks`, spot)).statusCode).toBe(403);
    expect((await call('arjun.analyst', 'GET', `/cases/${c.id}/tasks`)).statusCode).toBe(403);

    const mine = (await call('ravi.officer', 'GET', '/tasks/mine')).json() as {
      items: Array<{ id: string; caseCode: string; radiusM: number; can: { complete: boolean } }>;
    };
    const got = mine.items.find((i) => i.id === task.id);
    expect(got).toMatchObject({ radiusM: 150, can: { complete: true } });
    expect(got?.caseCode).toMatch(/^LV-CASE-/);

    // Someone else cannot complete it; the officer can, linking evidence; a retry is harmless.
    const ev = await upload(c.id);
    expect((await call('arjun.analyst', 'POST', `/tasks/${task.id}/complete`, {})).statusCode).toBe(
      403,
    );
    const done = await call('ravi.officer', 'POST', `/tasks/${task.id}/complete`, {
      evidenceIds: [ev],
      note: 'Two shops have CCTV',
    });
    expect(done.statusCode, done.body).toBe(200);
    expect(done.json()).toMatchObject({ status: 'DONE', evidence: [{ id: ev }] });
    const again = await call('ravi.officer', 'POST', `/tasks/${task.id}/complete`, {
      evidenceIds: [ev],
    });
    expect(again.json()).toMatchObject({ status: 'DONE', completionNote: 'Two shops have CCTV' });
    const frozen = await call('meera.investigator', 'PATCH', `/tasks/${task.id}`, { radiusM: 10 });
    expect(frozen.json().code).toBe('TASK_DONE');
  });

  it('lists items without location apart and flags implausible travel', async () => {
    const c = (
      await call('meera.investigator', 'POST', '/cases', {
        title: 'Map check',
        policeStation: 'VV Puram PS',
        offenceSections: [],
      })
    ).json() as { id: string };
    const [a, b, none] = [await upload(c.id), await upload(c.id), await upload(c.id)];
    const t0 = Date.now() - 3_600_000;
    for (const [id, lat, at] of [
      [a, 12.3, t0],
      [b, 12.66, t0 + 5 * 60_000],
    ] as const)
      await env.db.evidenceMetadata.update({
        where: { evidenceId: id },
        data: {
          lat,
          lon: 76.65,
          accuracyM: 12,
          locationSource: 'GPS',
          capturedAt: new Date(at),
          capturedAtSource: 'DEVICE',
        },
      });

    const r = await call('meera.investigator', 'GET', `/cases/${c.id}/map`);
    expect(r.statusCode, r.body).toBe(200);
    const m = r.json() as {
      points: Array<{ evidenceId: string; locationSource: string; accuracyM: number }>;
      noLocation: Array<{ evidenceId: string }>;
      conflicts: Array<{ kind: string; evidenceIds: string[] }>;
    };
    expect(m.points.map((p) => p.evidenceId).sort()).toEqual([a, b].sort());
    expect(m.points[0]).toMatchObject({ locationSource: 'GPS', accuracyM: 12 });
    expect(m.noLocation.map((p) => p.evidenceId)).toEqual([none]);
    expect(m.conflicts).toEqual([
      expect.objectContaining({ kind: 'TRAVEL_SPEED', evidenceIds: [a, b] }),
    ]);
    // The flag never moves or blocks anything.
    expect(
      (await env.db.evidenceMetadata.findUniqueOrThrow({ where: { evidenceId: b } })).lat,
    ).toBe(12.66);
    expect((await call('arjun.analyst', 'GET', `/cases/${c.id}/map`)).statusCode).toBe(403);
  });
});
