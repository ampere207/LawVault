// P3.6 public anchoring: batches of ledger events become Merkle leaves, the root is published (fake chain port
// here; the real Amoy contract is exercised by `make anchor-check`), and after confirmation the anchor is recorded
// on the ledger. Inclusion proofs are public and checkable without LawVault.
import { createHash, randomBytes } from 'node:crypto';
import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { AnchorService } from '../src/modules/anchoring/anchor.service';
import { anchorLeaf, rootFromProof, type MerkleStep } from '../src/modules/anchoring/merkle';
import {
  AnchorPort,
  PermanentAnchorError,
  type AnchorBatch,
  type Confirmation,
  type Submitted,
} from '../src/modules/anchoring/ports';
import { IngestService } from '../src/modules/evidence/ingest.service';
import { LedgerService } from '../src/modules/ledger/ledger.service';
import { LedgerPort } from '../src/modules/ledger/ports';
import { required, signIn, startEnv, type TestEnv } from './support/env';

let env: TestEnv;
const tokens: Record<string, string> = {};
let n = 0;
const sha = (b: Buffer | string) => createHash('sha256').update(b).digest('hex');

function call(who: string, method: 'GET' | 'POST', path: string, payload?: unknown) {
  return env.app.inject({
    method,
    url: `/api/v1${path}`,
    headers: {
      authorization: `Bearer ${required(tokens[who], who)}`,
      ...(method === 'POST' ? { 'idempotency-key': `anchor-${Date.now()}-${n++}` } : {}),
    },
    ...(payload === undefined ? {} : { payload: payload as Record<string, unknown> }),
  });
}

async function upload(caseId: string) {
  const bytes = randomBytes(1024);
  const init = await call('meera.investigator', 'POST', `/cases/${caseId}/uploads`, {
    filename: `item-${n}.jpg`,
    mimeType: 'image/jpeg',
    sizeBytes: bytes.length,
    sha256: sha(bytes),
    title: 'item',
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
  const evidenceId = (
    (await call('meera.investigator', 'GET', `/uploads/${id}`)).json() as { evidenceId: string }
  ).evidenceId;
  return { evidenceId, sha256: sha(bytes) };
}

/** Stands in for LawVaultAnchor on Amoy: write-once roots, confirmations arrive on the next poll. */
class FakeChain extends AnchorPort {
  readonly network = 'POLYGON_AMOY' as const;
  roots = new Map<number, string>();
  polls = new Map<string, number>();
  failSubmits = 0;
  submit(b: AnchorBatch): Promise<Submitted> {
    if (this.failSubmits > 0) {
      this.failSubmits--;
      return Promise.reject(new Error('rpc unreachable'));
    }
    const have = this.roots.get(b.batchId);
    if (have && have !== b.root)
      return Promise.reject(new PermanentAnchorError('batch holds a different root'));
    this.roots.set(b.batchId, b.root);
    const txHash = `0x${sha(`tx-${b.batchId}`)}`;
    return Promise.resolve({
      network: this.network,
      txHash,
      chainId: 80002,
      contract: `0x${'ab'.repeat(20)}`,
      final: false,
    });
  }
  confirm(txHash: string): Promise<Confirmation> {
    const k = (this.polls.get(txHash) ?? 0) + 1;
    this.polls.set(txHash, k);
    return Promise.resolve(
      k < 2
        ? { state: 'PENDING', confirmations: 1 }
        : { state: 'CONFIRMED', blockNumber: 1234, confirmations: 5 },
    );
  }
}

const OTS_CAL = 'https://calendar.example.org';

class FakeOts extends AnchorPort {
  readonly network = 'OTS' as const;
  submit(): Promise<Submitted> {
    return Promise.resolve({
      network: 'OTS',
      txHash: null,
      chainId: null,
      contract: null,
      final: true,
      // A pending attestation straight on the root, as a calendar answers.
      otsReceipt: Buffer.concat([
        Buffer.from('0083dfe30d2ef90c8e', 'hex'),
        Buffer.from([OTS_CAL.length + 1, OTS_CAL.length]),
        Buffer.from(OTS_CAL),
      ]),
    });
  }
  confirm(): Promise<Confirmation> {
    return Promise.resolve({ state: 'CONFIRMED', blockNumber: 0, confirmations: 0 });
  }
}

/** Test seam: swap the ports the module built from config (noop under NODE_ENV=test). */
function usePorts(port: AnchorPort, fallback: AnchorPort | null = null) {
  Object.assign(env.app.get(AnchorService) as unknown as Record<string, unknown>, {
    port,
    fallback,
  });
}

interface Proof {
  batchId: number;
  network: string;
  status: string;
  merkleRoot: string;
  txHash: string | null;
  explorerUrl: string | null;
  fields: Parameters<typeof anchorLeaf>[0];
  leaf: string;
  proof: MerkleStep[];
}

let caseId = '';
let first: { evidenceId: string; sha256: string };

beforeAll(async () => {
  env = await startEnv();
  for (const u of [
    'meera.investigator',
    'rohan.supervisor',
    'priya.court',
    'suresh.admin',
    'arjun.analyst',
  ])
    tokens[u] = (await signIn(env, u)).accessToken;
  caseId = (
    await call('meera.investigator', 'POST', '/cases', {
      title: 'Anchoring',
      policeStation: 'Mandi PS',
      offenceSections: ['BNS 303(2)'],
    })
  ).json().id as string;
  first = await upload(caseId);
}, 300_000);
afterAll(async () => env?.stop());

describe('public anchoring (P3.6)', () => {
  it('only supervisors and admins may run it; supervisors, court and admins may list', async () => {
    for (const who of ['meera.investigator', 'arjun.analyst', 'priya.court'])
      expect((await call(who, 'POST', '/admin/anchors/run')).statusCode, who).toBe(403);
    for (const who of ['meera.investigator', 'arjun.analyst'])
      expect((await call(who, 'GET', '/anchors')).statusCode, who).toBe(403);
    for (const who of ['rohan.supervisor', 'priya.court', 'suresh.admin'])
      expect((await call(who, 'GET', '/anchors')).statusCode, who).toBe(200);
    const audit = await env.db.auditEvent.findFirst({
      where: { action: 'anchor.run', result: 'DENY' },
    });
    expect(audit).toBeTruthy();
  });

  it('noop mode batches events and keeps a checkable proof, marked as published nowhere', async () => {
    const before = (await call('rohan.supervisor', 'GET', '/anchors')).json();
    expect(before.unanchoredEvents).toBeGreaterThan(0);
    const r = await call('suresh.admin', 'POST', '/admin/anchors/run');
    expect(r.statusCode, r.body).toBe(200);
    const a = r.json().anchor;
    expect(a).toMatchObject({ batchId: 1, network: 'NOOP', status: 'CONFIRMED', txHash: null });
    expect(a.eventCount).toBe(before.unanchoredEvents);
    // Nothing new: no empty batch.
    expect((await call('suresh.admin', 'POST', '/admin/anchors/run')).json().anchor).toBeNull();
  });

  it('a public proof for the registration event leads to the batch root', async () => {
    const leaf = await env.db.anchorLeaf.findFirstOrThrow({
      where: { evidenceId: first.evidenceId, kind: 'CUSTODY' },
    });
    const r = await env.app.inject({
      method: 'GET',
      url: `/api/v1/public/anchors/1/proof/${leaf.leaf}`,
    });
    expect(r.statusCode, r.body).toBe(200);
    const p = r.json() as Proof;
    expect(p.fields).toMatchObject({ eventType: 'REGISTERED', sha256: first.sha256 });
    expect(anchorLeaf(p.fields)).toBe(p.leaf);
    expect(rootFromProof(p.leaf, p.proof)).toBe(p.merkleRoot);
    const miss = await env.app.inject({
      method: 'GET',
      url: `/api/v1/public/anchors/1/proof/${'0'.repeat(64)}`,
    });
    expect(miss.statusCode).toBe(404);
  });

  it('on a public chain: submitted, confirmed after N blocks, then recorded on the ledger', async () => {
    const chain = new FakeChain();
    usePorts(chain);
    const item = await upload(caseId);
    const run = (await call('rohan.supervisor', 'POST', '/admin/anchors/run')).json().anchor;
    expect(run).toMatchObject({ batchId: 2, network: 'POLYGON_AMOY', status: 'SUBMITTED' });
    expect(run.explorerUrl).toBe(`https://amoy.polygonscan.com/tx/${run.txHash}`);
    await env.app.get(AnchorService).cycle(false);
    const a = await env.db.anchor.findUniqueOrThrow({ where: { batchId: 2 } });
    expect(a.status).toBe('RECORDED');
    expect(a.chainBlockNumber).toBe(1234n);
    expect(a.ledgerTxId).toBeTruthy();
    const rec = JSON.parse(await env.app.get(LedgerPort).evaluate('POLICE', 'GetAnchor', a.id));
    expect(rec).toMatchObject({
      batchId: 2,
      merkleRoot: a.merkleRoot,
      network: 'POLYGON_AMOY',
      externalTxHash: a.txHash,
    });
    expect(chain.roots.get(2)).toBe(a.merkleRoot);

    // The public QR answer carries the proof, and it checks out against the published root.
    const qr = await call('meera.investigator', 'POST', `/evidence/${item.evidenceId}/qr`);
    expect(qr.statusCode, qr.body).toBe(200);
    const v = await env.app.inject({
      method: 'GET',
      url: `/api/v1/public/verify/${qr.json().token}`,
    });
    const anchor = v.json().anchor as Proof;
    expect(anchor).toMatchObject({ batchId: 2, status: 'RECORDED', network: 'POLYGON_AMOY' });
    expect(anchor.fields.sha256).toBe(item.sha256);
    expect(rootFromProof(anchorLeaf(anchor.fields), anchor.proof)).toBe(chain.roots.get(2));
    expect(JSON.stringify(v.json())).not.toContain('Anchoring');
  });

  it('falls back to OpenTimestamps when the chain keeps failing', async () => {
    const chain = new FakeChain();
    chain.failSubmits = 99;
    usePorts(chain, new FakeOts());
    await upload(caseId);
    const svc = env.app.get(AnchorService);
    const a1 = await svc.cycle(true);
    expect(a1).toMatchObject({ status: 'PENDING', attempts: 1 });
    expect(a1?.lastError).toContain('rpc unreachable');
    // Three primary failures, then the next attempt goes to the fallback.
    await svc.cycle(false);
    await svc.cycle(false);
    await svc.cycle(false);
    const a = await env.db.anchor.findUniqueOrThrow({ where: { batchId: 3 } });
    expect(a).toMatchObject({ network: 'OTS', status: 'RECORDED', txHash: null });
    expect(a.otsReceipt).toBeTruthy();
  });

  it('OpenTimestamps receipts are upgraded with the Bitcoin path and served as a public .ots file', async () => {
    const svc = env.app.get(AnchorService);
    const a = await env.db.anchor.findUniqueOrThrow({ where: { batchId: 3 } });
    const asked: string[] = [];
    let ready = false;
    svc.otsFetch = (url) => {
      asked.push(String(url));
      return Promise.resolve(
        ready
          ? new Response(
              // sha256, then a Bitcoin block header attestation at height 900000 (varuint a0f736).
              Buffer.from('08000588960d73d7190103a0f736', 'hex'),
              { status: 200 },
            )
          : new Response(null, { status: 404 }),
      );
    };
    const t0 = new Date();
    // Not in Bitcoin yet: checked, unchanged.
    expect(await svc.upgradeOtsReceipts(t0)).toEqual([]);
    expect(asked).toEqual([`${OTS_CAL}/timestamp/${a.merkleRoot}`]);
    let now = await env.db.anchor.findUniqueOrThrow({ where: { batchId: 3 } });
    expect(now.otsBitcoinHeight).toBeNull();
    expect(Buffer.from(now.otsReceipt ?? []).equals(Buffer.from(a.otsReceipt ?? []))).toBe(true);
    // Asked again only after the check interval.
    ready = true;
    expect(await svc.upgradeOtsReceipts(new Date(t0.getTime() + 60_000))).toEqual([]);
    expect(await svc.upgradeOtsReceipts(new Date(t0.getTime() + 2 * 3600_000))).toEqual([3]);
    now = await env.db.anchor.findUniqueOrThrow({ where: { batchId: 3 } });
    expect(now.otsBitcoinHeight).toBe(900_000);
    // Done: never asked again.
    expect(await svc.upgradeOtsReceipts(new Date(t0.getTime() + 9 * 3600_000))).toEqual([]);
    expect(asked).toHaveLength(2);

    const list = (await call('rohan.supervisor', 'GET', '/anchors')).json() as {
      items: Array<{ batchId: number; ots: unknown }>;
    };
    expect(list.items.find((x) => x.batchId === 3)?.ots).toMatchObject({ bitcoinHeight: 900_000 });
    expect(list.items.find((x) => x.batchId === 1)?.ots).toBeNull();

    const f = await env.app.inject({ method: 'GET', url: '/api/v1/public/anchors/3/ots' });
    expect(f.statusCode, f.body).toBe(200);
    expect(f.headers['content-type']).toContain('application/vnd.opentimestamps.v1');
    const file = f.rawPayload;
    expect(file.subarray(0, 31).toString('latin1')).toContain('OpenTimestamps');
    expect(file.subarray(33, 65).toString('hex')).toBe(a.merkleRoot);
    expect(file.subarray(65).equals(Buffer.from(now.otsReceipt ?? []))).toBe(true);
    expect(
      (await env.app.inject({ method: 'GET', url: '/api/v1/public/anchors/1/ots' })).statusCode,
    ).toBe(404);
  });

  it('a batch id that already holds another root fails for a person to look at', async () => {
    const chain = new FakeChain();
    chain.roots.set(4, 'f'.repeat(64));
    usePorts(chain);
    await upload(caseId);
    const a = await env.app.get(AnchorService).cycle(true);
    expect(a).toMatchObject({ batchId: 4, status: 'FAILED' });
    expect(a?.lastError).toContain('different root');
  });

  it('anchor batches and leaves cannot be rewritten or deleted', async () => {
    await expect(
      env.db.anchor.update({ where: { batchId: 1 }, data: { merkleRoot: 'a'.repeat(64) } }),
    ).rejects.toThrow(/write-once/);
    await expect(env.db.anchor.delete({ where: { batchId: 1 } })).rejects.toThrow(/permanent/);
    const leaf = await env.db.anchorLeaf.findFirstOrThrow({});
    await expect(
      env.db.anchorLeaf.update({ where: { id: leaf.id }, data: { leaf: 'b'.repeat(64) } }),
    ).rejects.toThrow();
  });
});
