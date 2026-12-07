// P3.5 acceptance on the running stack (`make dossier-check`): generate a dossier through the API with the real
// Typst + PAdES renderer, then verify it the way a recipient would: PDF hash, warnings printed in the PDF, the
// PAdES signature intact, the manifest's canonical hash and Ed25519 signature, and the public QR check against
// the ledger. Leaves a "Dossier check" case with its dossier for the UI.
import canonicalize from 'canonicalize';
import { execFileSync } from 'node:child_process';
import { createHash, createPublicKey, randomBytes, verify } from 'node:crypto';
import { mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { resolve } from 'node:path';
import { generate } from 'otplib';

const API = process.env['DEMO_API'] ?? 'http://127.0.0.1:3000';
const BASE = `${API}/api/v1`;
const password = /^SEED_PASSWORD=(.*)$/m.exec(readFileSync('infra/.env', 'utf8'))?.[1]?.trim();
const seedOut = readFileSync('infra/.data/seed-output.txt', 'utf8');
const sleep = (ms: number) => new Promise((r) => setTimeout(r, ms));
const sha = (b: Buffer | string) => createHash('sha256').update(b).digest('hex');
let failures = 0;
const PY = resolve('services/ai/.venv/bin/python');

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

async function upload(token: string, caseId: string, filename: string, mimeType: string) {
  const bytes = randomBytes(4096);
  const init = await call('POST', `/cases/${caseId}/uploads`, token, {
    filename,
    mimeType,
    sizeBytes: bytes.length,
    sha256: sha(bytes),
    title: filename,
  });
  if (init.status !== 201) throw new Error(`declare ${filename}: ${init.status}`);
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
  for (let i = 0; i < 120; i++) {
    const u = await call('GET', `/uploads/${String(init.json['id'])}`, token);
    if (u.json['evidenceId']) return String(u.json['evidenceId']);
    if (u.json['state'] === 'FAILED')
      throw new Error(`${filename}: ${String(u.json['failureCode'])}`);
    await sleep(500);
  }
  throw new Error(`${filename}: not finalized`);
}

async function main() {
  const token = await signIn('meera.investigator');
  const c = await call('POST', '/cases', token, {
    title: 'Dossier check',
    policeStation: 'Mandi PS',
    offenceSections: ['BNS 303(2)'],
  });
  const caseId = String(c.json['id']);
  console.log(`case ${String(c.json['code'])}`);
  await upload(token, caseId, 'scene-photo.jpg', 'image/jpeg');
  await upload(token, caseId, 'search-video.mp4', 'video/mp4');

  console.log('generate');
  const g = await call('POST', `/cases/${caseId}/dossiers`, token, {});
  check(
    g.status === 201,
    `dossier generated (HTTP ${g.status}${g.json['code'] ? `, ${String(g.json['code'])}` : ''})`,
  );
  if (g.status !== 201) throw new Error(JSON.stringify(g.json));
  let d = g.json;
  for (let i = 0; i < 60 && d['status'] === 'REGISTERING'; i++) {
    await sleep(1000);
    d = (await call('GET', `/dossiers/${String(d['id'])}`, token)).json;
  }
  check(
    d['status'] === 'REGISTERED',
    `registered on the ledger (tx ${String(d['registeredTxId'])})`,
  );
  check(
    d['warnings'] > 0,
    `${String(d['warnings'])} warning(s), ${String(d['blockers'])} blocker(s) evaluated`,
  );

  console.log('PDF');
  const res = await fetch(`${BASE}/dossiers/${String(d['id'])}/pdf`, {
    headers: { authorization: `Bearer ${token}` },
  });
  const pdf = Buffer.from(await res.arrayBuffer());
  check(res.status === 200 && pdf.subarray(0, 5).toString() === '%PDF-', 'PDF served');
  check(sha(pdf) === d['pdfSha256'], 'SHA-256 of the downloaded PDF equals the registered hash');
  mkdirSync('infra/.data/dossier-check', { recursive: true });
  const file = `infra/.data/dossier-check/${String(d['code'])}.pdf`;
  writeFileSync(file, pdf);
  const info = JSON.parse(
    execFileSync(PY, ['-m', 'lawvault_ai.dossier.inspect', resolve(file)], {
      cwd: 'services/ai',
      encoding: 'utf8',
      stdio: ['ignore', 'pipe', 'ignore'],
    }),
  ) as {
    text: string;
    signatures: Array<{
      intact: boolean;
      coverage: string;
      signerCertSha256: string;
      signer: string;
    }>;
  };
  check(/WARNING/.test(info.text), 'warnings are printed in the PDF');
  check(/capture time missing/.test(info.text), 'missing capture time is printed as missing');
  check(
    /not anchored yet/.test(info.text),
    'anchoring section says the dossier is not anchored yet',
  );
  const sig = info.signatures[0];
  check(
    info.signatures.length === 1 && !!sig?.intact && sig.coverage === 'ENTIRE_FILE',
    `PAdES signature intact over the whole file (${sig?.signer ?? 'none'})`,
  );
  check(sig?.signerCertSha256 === d['signerCertSha256'], 'signing certificate is the one recorded');
  // One flipped byte breaks the signature and the hash.
  const bad = Buffer.from(pdf);
  const at = Math.floor(bad.length / 3);
  bad[at] = (bad[at] ?? 0) ^ 1;
  writeFileSync(`${file}.tampered`, bad);
  const badInfo = JSON.parse(
    execFileSync(PY, ['-m', 'lawvault_ai.dossier.inspect', resolve(`${file}.tampered`)], {
      cwd: 'services/ai',
      encoding: 'utf8',
      stdio: ['ignore', 'pipe', 'ignore'],
    }),
  ) as { signatures: Array<{ intact: boolean }> };
  check(
    sha(bad) !== d['pdfSha256'] && badInfo.signatures[0]?.intact === false,
    'a one-byte change fails both the hash and the PAdES signature',
  );

  console.log('manifest');
  const mres = await fetch(`${BASE}/dossiers/${String(d['id'])}/manifest`, {
    headers: { authorization: `Bearer ${token}` },
  });
  const mfile = (await mres.json()) as {
    manifest: Json;
    signature: { kid: string; value: string };
  };
  writeFileSync(
    `infra/.data/dossier-check/${String(d['code'])}-manifest.json`,
    JSON.stringify(mfile, null, 2),
  );
  const bytes = Buffer.from(canonicalize(mfile.manifest) ?? '', 'utf8');
  check(
    sha(bytes) === d['manifestSha256'],
    'canonical (JCS) SHA-256 of the manifest equals the registered hash',
  );
  const keys = (await call('GET', '/public/keys')).json['keys'] as Array<{
    kid: string;
    publicKey: string;
    use: string;
  }>;
  const key = keys.find((k) => k.use === 'dossier' && k.kid === mfile.signature.kid);
  const pub = key
    ? createPublicKey({
        key: Buffer.concat([
          Buffer.from('302a300506032b6570032100', 'hex'),
          Buffer.from(key.publicKey, 'base64url'),
        ]),
        format: 'der',
        type: 'spki',
      })
    : null;
  check(
    !!pub && verify(null, bytes, pub, Buffer.from(mfile.signature.value, 'base64url')),
    `manifest Ed25519 signature valid with published key ${mfile.signature.kid}`,
  );
  check(mfile.manifest['pdfSha256'] === d['pdfSha256'], 'manifest names the registered PDF hash');

  console.log('public verify');
  const tok = String(d['verifyUrl']).split('/v/')[1] ?? '';
  const pv = await call('GET', `/public/dossiers/verify/${tok}`);
  check(
    pv.status === 200 && pv.json['ledger']?.['state'] === 'CONFIRMED',
    `public QR check: ledger ${String(pv.json['ledger']?.['state'])}`,
  );
  check(
    !JSON.stringify(pv.json).includes('Dossier check'),
    'public answer carries no case content',
  );
  console.log(`\nverify page: ${String(d['verifyUrl'])}`);
  console.log(`files: infra/.data/dossier-check/`);
  if (failures) {
    console.error(`\n${failures} check(s) failed`);
    process.exit(1);
  }
  console.log('\nP3.5 dossier: all checks passed');
}

main().catch((e: unknown) => {
  console.error((e as Error).message);
  process.exit(1);
});
