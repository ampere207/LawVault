// `make alerts-check` (spec §11.7, §11.8 reconcile-ledger) on the running stack: a supervisor runs the time and
// consistency alert rules now, with reconciliation batches until every registered item has been compared with the
// real ledger record once, then the open alerts are summarised by kind and severity. Prints counts only.
import { randomUUID } from 'node:crypto';
import { readFileSync } from 'node:fs';
import { generate } from 'otplib';

const API = process.env['DEMO_API'] ?? 'http://127.0.0.1:3000';
const BASE = `${API}/api/v1`;
const password = /^SEED_PASSWORD=(.*)$/m.exec(readFileSync('infra/.env', 'utf8'))?.[1]?.trim();
const seedOut = readFileSync('infra/.data/seed-output.txt', 'utf8');
const sleep = (ms: number) => new Promise((r) => setTimeout(r, ms));

type Json = Record<string, any>; // eslint-disable-line @typescript-eslint/no-explicit-any

async function call(method: string, path: string, token?: string, body?: unknown) {
  const res = await fetch(BASE + path, {
    method,
    headers: {
      'user-agent': 'lawvault-alerts-check/1.0',
      ...(body !== undefined ? { 'content-type': 'application/json' } : {}),
      ...(token ? { authorization: `Bearer ${token}` } : {}),
      ...(method === 'POST' ? { 'idempotency-key': randomUUID() } : {}),
    },
    body: body !== undefined ? JSON.stringify(body) : undefined,
  });
  return { status: res.status, json: (await res.json().catch(() => ({}))) as Json };
}

async function signIn(username: string): Promise<string> {
  const line = seedOut.split('\n').find((l) => l.includes(username) && l.includes('TOTP secret:'));
  const secret = line?.split('TOTP secret:')[1]?.trim().split(' ')[0];
  if (!secret || !password)
    throw new Error(`no seeded credentials for ${username} (run make seed)`);
  const login = await call('POST', '/auth/login', undefined, { username, password });
  for (let i = 0; i < 3; i++) {
    const v = await call('POST', '/auth/mfa/verify', undefined, {
      mfaToken: login.json['mfaToken'],
      code: await generate({ secret }),
    });
    if (v.status === 200) return v.json['accessToken'] as string;
    await sleep(31_000 - (Date.now() % 30_000));
  }
  throw new Error(`sign-in failed for ${username}`);
}

async function main() {
  const kavya = await signIn('kavya.supervisor');
  const total = {
    approvalsPending: 0,
    transfersNotAccepted: 0,
    anchorFailures: 0,
    ledgerRefusals: 0,
  };
  let checked = 0;
  let diverged = 0;
  const started = Date.now();
  // One batch per call; a batch shorter than the batch size means the walk wrapped round.
  for (let round = 0; round < 50; round++) {
    const r = await call('POST', '/admin/alerts/run', kavya, { reconcile: true });
    if (r.status !== 200) throw new Error(`run refused: ${r.status} ${r.json['code'] ?? ''}`);
    for (const k of Object.keys(total) as (keyof typeof total)[]) total[k] += r.json[k] as number;
    const rec = r.json['reconcile'] as { checked: number; diverged: number; unavailable: boolean };
    checked += rec.checked;
    diverged += rec.diverged;
    if (rec.unavailable) {
      console.log('  ledger did not answer: reconciliation paused (an outage, not divergence)');
      break;
    }
    if (rec.checked < 200) break; // ALERT_RECONCILE_BATCH default
  }
  console.log(
    `Rules run in ${Date.now() - started} ms: new alerts approvals=${total.approvalsPending} ` +
      `transfers=${total.transfersNotAccepted} anchors=${total.anchorFailures} refusals=${total.ledgerRefusals}`,
  );
  console.log(`Reconciled ${checked} registered item(s) against the ledger: ${diverged} differ`);

  const list = await call('GET', '/alerts?status=open&limit=200', kavya);
  const by = new Map<string, number>();
  for (const a of list.json['items'] as Json[]) {
    const key = `${a['severity']} ${a['kind']}`;
    by.set(key, (by.get(key) ?? 0) + 1);
  }
  console.log(`Open alerts for kavya.supervisor: ${list.json['counts']['open']}`);
  for (const [k, n] of [...by].sort()) console.log(`  ${k}: ${n}`);
}

main().catch((e: unknown) => {
  console.error((e as Error).message);
  process.exit(1);
});
