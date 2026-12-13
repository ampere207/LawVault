// Acceptance on the running stack (`make audit-check`): audit batches (spec §11.6), their roots in public anchoring,
// the OpenTimestamps upgrade, and approval policies (spec §11.4) on the real ledger.
//   1. only the system admin may list batches; every batch is RECORDED and verifies (chain, root, ledger record);
//   2. an anchor run includes the recorded audit roots; each proof folds to the root published on Amoy;
//   3. OpenTimestamps batches: the receipt is taken to its calendar (read-only here) and the stored state shown;
//   4. a stricter TRANSFER policy reaches the chaincode (2 approvers, 24 h), the request is cancelled, and the
//      policy is put back.
// Credentials come from infra/.env and the seed output and are never printed. Needs the host DATABASE_URL to read
// anchor leaves (they are not listed by the API).
import { PrismaPg } from '@prisma/adapter-pg';
import canonicalize from 'canonicalize';
import { Contract, JsonRpcProvider } from 'ethers';
import { createHash, randomBytes } from 'node:crypto';
import { readFileSync } from 'node:fs';
import { generate } from 'otplib';
import { PrismaClient } from '../generated/prisma/client';
import { upgradeReceipt } from '../modules/anchoring/ots';

const API = process.env['DEMO_API'] ?? 'http://127.0.0.1:3000';
const BASE = `${API}/api/v1`;
const envText = readFileSync('infra/.env', 'utf8');
const envValue = (k: string) => new RegExp(`^${k}=(.*)$`, 'm').exec(envText)?.[1]?.trim();
const password = envValue('SEED_PASSWORD');
const seedOut = readFileSync('infra/.data/seed-output.txt', 'utf8');
const sleep = (ms: number) => new Promise((r) => setTimeout(r, ms));
const sha = (b: Buffer | string) => createHash('sha256').update(b).digest('hex');
let failures = 0;

type Json = Record<string, any>; // eslint-disable-line @typescript-eslint/no-explicit-any

function check(ok: boolean, text: string) {
  console.log(`  ${ok ? '✓' : '✗'} ${text}`);
  if (!ok) failures++;
}

async function call(method: string, path: string, token?: string, body?: unknown) {
  const res = await fetch(BASE + path, {
    method,
    headers: {
      ...(body !== undefined ? { 'content-type': 'application/json' } : {}),
      ...(token ? { authorization: `Bearer ${token}` } : {}),
      ...(method === 'POST' ? { 'idempotency-key': crypto.randomUUID() } : {}),
    },
    body: body !== undefined ? JSON.stringify(body) : undefined,
  });
  let json: Json = {};
  try {
    json = (await res.json()) as Json;
  } catch {
    /* empty */
  }
  return { status: res.status, json };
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

function foldProof(leaf: string, proof: Array<{ sibling: string; position: string }>) {
  let node = createHash('sha256')
    .update(Buffer.concat([Buffer.of(0), Buffer.from(leaf, 'hex')]))
    .digest();
  for (const s of proof) {
    const sib = Buffer.from(s.sibling, 'hex');
    const parts = s.position === 'left' ? [sib, node] : [node, sib];
    node = createHash('sha256')
      .update(Buffer.concat([Buffer.of(1), ...parts]))
      .digest();
  }
  return node.toString('hex');
}

async function uploadItem(token: string) {
  const c = await call('POST', '/cases', token, {
    title: 'Approval policy check',
    policeStation: 'Mandi PS',
    offenceSections: ['BNS 303(2)'],
  });
  const caseId = String(c.json['id']);
  const bytes = randomBytes(2048);
  const init = await call('POST', `/cases/${caseId}/uploads`, token, {
    filename: 'policy-check.jpg',
    mimeType: 'image/jpeg',
    sizeBytes: bytes.length,
    sha256: sha(bytes),
    title: 'policy-check.jpg',
  });
  await fetch(API + String(init.json['uploadUrl']), {
    method: 'PATCH',
    headers: {
      authorization: `Bearer ${token}`,
      'tus-resumable': '1.0.0',
      'content-type': 'application/offset+octet-stream',
      'upload-offset': '0',
    },
    body: bytes,
  });
  let evidenceId = '';
  for (let i = 0; i < 120 && !evidenceId; i++) {
    const u = await call('GET', `/uploads/${String(init.json['id'])}`, token);
    evidenceId = String(u.json['evidenceId'] ?? '');
    if (!evidenceId) await sleep(500);
  }
  for (let i = 0; i < 60; i++) {
    const e = await call('GET', `/evidence/${evidenceId}`, token);
    if (e.json['registeredTxId']) break;
    await sleep(1000);
  }
  return { code: String(c.json['code']), evidenceId };
}

async function main() {
  const db = new PrismaClient({
    adapter: new PrismaPg({ connectionString: process.env['DATABASE_URL'] ?? '' }),
  });
  const admin = await signIn('suresh.admin');
  const supervisor = await signIn('kavya.supervisor');
  const investigator = await signIn('meera.investigator');
  try {
    console.log('audit batches');
    check(
      (await call('GET', '/audit/batches', investigator)).status === 403 &&
        (await call('GET', '/audit/batches', supervisor)).status === 403,
      'investigator and supervisor are refused (system admin only)',
    );
    const run = await call('POST', '/audit/batches/run', admin);
    check(
      run.status === 200,
      `cut now: ${(run.json['batches'] as Json[] | undefined)?.length ?? 0} new batch(es)`,
    );
    const list = await call('GET', '/audit/batches?limit=100', admin);
    const batches = (list.json['items'] as Json[]) ?? [];
    check(
      batches.length > 0 && batches.every((b) => b['status'] === 'RECORDED'),
      `${batches.length} batches, all RECORDED on Fabric; ${String(list.json['unbatchedEvents'])} event(s) waiting`,
    );
    let ok = 0;
    for (const b of batches) {
      const v = await call('GET', `/audit/batches/${String(b['id'])}/verify`, admin);
      const r = v.json;
      if (v.status === 200 && r['valid'] === true && r['ledger']?.['state'] === 'MATCHES') ok++;
      else
        console.log(
          `    batch ${String(b['number'])}: chain ${String(r['chain']?.['valid'])}, root ${String(r['rootMatches'])}, ledger ${String(r['ledger']?.['state'])}`,
        );
    }
    check(
      ok === batches.length,
      `${ok}/${batches.length} verify: hash links, recomputed root, root on Fabric`,
    );

    console.log('audit roots in public anchoring');
    const ar = await call('POST', '/admin/anchors/run', supervisor);
    const a0 = ar.json['anchor'] as Json | null;
    let anchorId = a0 ? Number(a0['batchId']) : null;
    if (a0) {
      let a = a0;
      for (let i = 0; i < 60 && !['RECORDED', 'FAILED'].includes(String(a['status'])); i++) {
        await sleep(10_000);
        const l = await call('GET', '/anchors?limit=20', supervisor);
        a = (l.json['items'] as Json[]).find((x) => x['batchId'] === a0['batchId']) ?? a;
        process.stdout.write(`  … batch ${String(a['batchId'])} ${String(a['status'])}\n`);
      }
      check(
        a['status'] === 'RECORDED',
        `anchor batch ${String(a['batchId'])} (${String(a['eventCount'])} leaves) ${String(a['status'])} on ${String(a['network'])}`,
      );
    } else console.log('  (nothing new to anchor)');
    const leaves = await db.anchorLeaf.findMany({
      where: { kind: 'AUDIT_BATCH' },
      include: { anchor: true },
    });
    const recorded = await db.auditBatch.count({ where: { status: 'RECORDED' } });
    check(
      leaves.length === recorded,
      `${leaves.length}/${recorded} recorded audit roots are anchor leaves`,
    );
    const rpc = envValue('AMOY_RPC_URL');
    let folded = 0;
    let onChainOk = 0;
    const roots = new Map<number, string>();
    for (const l of leaves) {
      anchorId ??= l.anchor.batchId;
      const p = await call('GET', `/public/anchors/${l.anchor.batchId}/proof/${l.leaf}`);
      const fields = p.json['fields'] as Json;
      const leaf = sha(canonicalize(fields) ?? '');
      const root = foldProof(leaf, p.json['proof'] as Array<{ sibling: string; position: string }>);
      if (
        leaf === l.leaf &&
        root === p.json['merkleRoot'] &&
        fields['eventType'] === 'AUDIT_BATCH_RECORDED'
      )
        folded++;
      if (rpc && l.anchor.network === 'POLYGON_AMOY' && l.anchor.contract) {
        if (!roots.has(l.anchor.batchId))
          roots.set(
            l.anchor.batchId,
            String(
              await new Contract(
                l.anchor.contract,
                ['function roots(uint64) view returns (bytes32)'],
                new JsonRpcProvider(rpc, 80002, { staticNetwork: true }),
              ).getFunction('roots')(l.anchor.batchId),
            ),
          );
        if (roots.get(l.anchor.batchId) === `0x${root}`) onChainOk++;
      }
    }
    check(
      folded === leaves.length,
      `${folded}/${leaves.length} public proofs: leaf = SHA-256(JCS(fields)), folds to the batch root`,
    );
    check(
      onChainOk === leaves.length,
      `${onChainOk}/${leaves.length} roots read from Amoy (not through LawVault) match`,
    );

    console.log('OpenTimestamps receipts');
    const ots = await db.anchor.findMany({ where: { network: 'OTS', otsReceipt: { not: null } } });
    for (const a of ots) {
      const r = await upgradeReceipt(
        Buffer.from(a.merkleRoot, 'hex'),
        Buffer.from(a.otsReceipt ?? []),
      );
      console.log(
        `  batch ${a.batchId}: calendar answer ${r.bitcoinHeights.length ? `Bitcoin block ${r.bitcoinHeights[0]}` : r.failed.length ? `none (${r.failed.map((f) => f.reason).join(', ')}; availability, not a verdict)` : 'not in Bitcoin yet'}` +
          `; stored: ${a.otsBitcoinHeight ? `block ${a.otsBitcoinHeight}` : 'not upgraded yet'}` +
          `, last checked ${a.otsCheckedAt?.toISOString() ?? 'never'}`,
      );
      const f = await fetch(`${BASE}/public/anchors/${a.batchId}/ots`);
      check(
        f.status === 200,
        `batch ${a.batchId}: public .ots download (${f.headers.get('content-type')})`,
      );
    }

    console.log('approval policy on the ledger');
    const set = (requiredApprovers: number, ttlHours: number, reason: string) =>
      fetch(`${BASE}/approval-policies/TRANSFER`, {
        method: 'PATCH',
        headers: { authorization: `Bearer ${admin}`, 'content-type': 'application/json' },
        body: JSON.stringify({ requiredApprovers, ttlHours, reason }),
      });
    // Whatever is in force now (the demo config uses 2 approvers) is put back afterwards.
    const current = await call('GET', '/approval-policies', admin);
    const before = (current.json['items'] as Json[] | undefined)?.find(
      (p) => p['kind'] === 'TRANSFER',
    );
    const prev = {
      approvers: Number(before?.['requiredApprovers'] ?? 1),
      ttl: Number(before?.['ttlHours'] ?? 72),
    };
    check(
      (await set(2, 24, 'audit-check: stricter policy reaches the chaincode')).status === 200,
      'TRANSFER policy set to 2 approvers, 24 h',
    );
    try {
      const item = await uploadItem(investigator);
      const req = await call('POST', '/approvals', investigator, {
        kind: 'TRANSFER',
        evidenceId: item.evidenceId,
        toOrg: 'FSL',
        reason: 'audit-check: policy on the ledger',
      });
      const ap = req.json['approval'] as Json | undefined;
      check(
        req.status === 201 && ap?.['required'] === 2,
        `request on ${item.code}: the ledger stored ${String(ap?.['required'])} required approvers`,
      );
      const hours = ap
        ? (Date.parse(String(ap['expiresAt'])) - Date.parse(String(ap['createdAt']))) / 3_600_000
        : 0;
      check(Math.abs(hours - 24) < 0.01, `ledger expiry ${hours.toFixed(2)} h after creation`);
      if (ap) {
        const one = await call('POST', `/approvals/${String(ap['id'])}/decide`, supervisor, {
          decision: 'APPROVE',
        });
        check(
          one.json['approval']?.['status'] === 'PENDING',
          'one approval of two keeps it PENDING',
        );
        const x = await call('POST', `/approvals/${String(ap['id'])}/cancel`, investigator);
        check(x.status === 200, 'request cancelled by its requester');
      }
    } finally {
      check(
        (await set(prev.approvers, prev.ttl, 'audit-check: back to the policy in force before'))
          .status === 200,
        `TRANSFER policy back to ${prev.approvers} approver(s), ${prev.ttl} h`,
      );
    }
  } finally {
    await db.$disconnect();
  }
  if (failures) {
    console.error(`\n${failures} check(s) failed`);
    process.exit(1);
  }
  console.log('\naudit batches, anchoring, OTS and approval policies: all checks passed');
}

main().catch((e: unknown) => {
  console.error(String((e as Error).message).split('\n')[0]);
  process.exit(1);
});
