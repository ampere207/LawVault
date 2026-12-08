// P3.6 acceptance on the running stack (`make anchor-check`): register an item, press "Anchor now", wait for the
// Amoy confirmations and the Fabric RecordAnchor, then check the public proof the way the verify portal does:
// leaf = SHA-256(JCS(fields)) with the file's hash, fold the Merkle proof, and compare with roots[batchId] read
// straight from the public chain (not through LawVault). `--run-only` just runs one anchor batch (`make anchor-now`).
import canonicalize from 'canonicalize';
import { Contract, JsonRpcProvider } from 'ethers';
import { createHash, randomBytes } from 'node:crypto';
import { readFileSync } from 'node:fs';
import { generate } from 'otplib';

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

const hexToBuf = (h: string) => Buffer.from(h, 'hex');
function foldProof(leaf: string, proof: Array<{ sibling: string; position: string }>) {
  let node = createHash('sha256')
    .update(Buffer.concat([Buffer.of(0), hexToBuf(leaf)]))
    .digest();
  for (const s of proof) {
    const sib = hexToBuf(s.sibling);
    const parts = s.position === 'left' ? [sib, node] : [node, sib];
    node = createHash('sha256')
      .update(Buffer.concat([Buffer.of(1), ...parts]))
      .digest();
  }
  return node.toString('hex');
}

async function main() {
  const supervisor = await signIn('kavya.supervisor');
  if (process.argv.includes('--run-only')) {
    const r = await call('POST', '/admin/anchors/run', supervisor);
    console.log(r.status === 200 ? JSON.stringify(r.json['anchor'], null, 2) : r.json);
    return;
  }
  const token = await signIn('meera.investigator');
  const c = await call('POST', '/cases', token, {
    title: 'Anchor check',
    policeStation: 'Mandi PS',
    offenceSections: ['BNS 303(2)'],
  });
  const caseId = String(c.json['id']);
  const bytes = randomBytes(4096);
  const fileSha = sha(bytes);
  const init = await call('POST', `/cases/${caseId}/uploads`, token, {
    filename: 'anchor-photo.jpg',
    mimeType: 'image/jpeg',
    sizeBytes: bytes.length,
    sha256: fileSha,
    title: 'anchor-photo.jpg',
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
  console.log(`case ${String(c.json['code'])}, item registered`);

  console.log('anchor now');
  const run = await call('POST', '/admin/anchors/run', supervisor);
  const a0 = run.json['anchor'] as Json | null;
  check(
    run.status === 200 && !!a0,
    `batch ${String(a0?.['batchId'])} built (${String(a0?.['eventCount'])} events)`,
  );
  if (!a0) throw new Error(JSON.stringify(run.json));
  check(a0['network'] === 'POLYGON_AMOY', `published on ${String(a0['network'])}`);
  let a = a0;
  for (let i = 0; i < 60 && !['RECORDED', 'FAILED'].includes(String(a['status'])); i++) {
    await sleep(10_000);
    const l = await call('GET', '/anchors?limit=20', supervisor);
    a = (l.json['items'] as Json[]).find((x) => x['batchId'] === a0['batchId']) ?? a;
    process.stdout.write(`  … ${String(a['status'])}\n`);
  }
  check(
    a['status'] === 'RECORDED',
    `confirmed on Amoy and recorded on Fabric (ledger tx ${String(a['ledgerTxId'])})`,
  );
  console.log(`  explorer: ${String(a['explorerUrl'])}`);

  console.log('public proof (as the portal checks it)');
  const qr = await call('POST', `/evidence/${evidenceId}/qr`, token);
  const tok = String(qr.json['token']);
  const v = await call('GET', `/public/verify/${tok}`);
  const p = v.json['anchor'] as Json | null;
  check(!!p, 'public verify answer carries an anchor proof');
  if (!p) throw new Error('no proof');
  check(p['fields']['sha256'] === fileSha, 'leaf commits to the SHA-256 of the file');
  const leaf = sha(canonicalize(p['fields']) ?? '');
  check(leaf === p['leaf'], 'leaf = SHA-256(JCS(fields))');
  const root = foldProof(leaf, p['proof'] as Array<{ sibling: string; position: string }>);
  check(root === p['merkleRoot'], 'Merkle proof folds to the batch root');
  const rpc = envValue('AMOY_RPC_URL');
  const addr = String(p['contract']);
  const onChain = rpc
    ? String(
        await new Contract(
          addr,
          ['function roots(uint64) view returns (bytes32)'],
          new JsonRpcProvider(rpc, 80002, { staticNetwork: true }),
        ).getFunction('roots')(p['batchId']),
      )
    : '';
  check(
    onChain === `0x${root}`,
    `roots[${String(p['batchId'])}] on Amoy (${addr}) equals the root`,
  );
  console.log(`\nverify page: ${String(qr.json['url'])}`);
  if (failures) {
    console.error(`\n${failures} check(s) failed`);
    process.exit(1);
  }
  console.log('\nP3.6 anchoring: all checks passed');
}

main().catch((e: unknown) => {
  console.error(String((e as Error).message).split('\n')[0]);
  process.exit(1);
});
