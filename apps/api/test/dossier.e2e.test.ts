// P3.5 acceptance: a recipient verifies the manifest and hashes; warnings are visible in the PDF.
// The real Typst/PAdES renderer is tested in services/ai (tests/test_dossier.py); here the text test renderer
// stands in, so what the PDF would print can be read back.
import canonicalize from 'canonicalize';
import { createHash, createPublicKey, randomBytes, verify } from 'node:crypto';
import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { IngestService } from '../src/modules/evidence/ingest.service';
import { LedgerService } from '../src/modules/ledger/ledger.service';
import type { MockLedger } from '../src/modules/ledger/mock-ledger';
import { LedgerPort } from '../src/modules/ledger/ports';
import { required, signIn, startEnv, type TestEnv } from './support/env';

let env: TestEnv;
const tokens: Record<string, string> = {};
let n = 0;
const sha = (b: Buffer | string) => createHash('sha256').update(b).digest('hex');

function call(who: string, method: 'GET' | 'POST' | 'PATCH', path: string, payload?: unknown) {
  return env.app.inject({
    method,
    url: `/api/v1${path}`,
    headers: {
      authorization: `Bearer ${required(tokens[who], who)}`,
      ...(method === 'POST' ? { 'idempotency-key': `dossier-${Date.now()}-${n++}` } : {}),
    },
    ...(payload === undefined ? {} : { payload: payload as Record<string, unknown> }),
  });
}

async function upload(caseId: string, mimeType: string, filename: string) {
  const bytes = randomBytes(2048);
  const init = await call('meera.investigator', 'POST', `/cases/${caseId}/uploads`, {
    filename,
    mimeType,
    sizeBytes: bytes.length,
    sha256: sha(bytes),
    title: filename,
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
  return (
    (await call('meera.investigator', 'GET', `/uploads/${id}`)).json() as { evidenceId: string }
  ).evidenceId;
}

let caseId = '';
let photo = '';
let video = '';

beforeAll(async () => {
  env = await startEnv();
  for (const u of [
    'meera.investigator',
    'arjun.analyst',
    'ravi.officer',
    'rohan.supervisor',
    'priya.court',
  ])
    tokens[u] = (await signIn(env, u)).accessToken;
  caseId = (
    await call('meera.investigator', 'POST', '/cases', {
      title: 'Warehouse theft #include("x") *case*',
      policeStation: 'Mandi PS',
      offenceSections: ['BNS 303(2)'],
    })
  ).json().id as string;
  photo = await upload(caseId, 'image/jpeg', 'scene.jpg');
  video = await upload(caseId, 'video/mp4', 'search.mp4');
}, 300_000);
afterAll(async () => env?.stop());

interface Dossier {
  id: string;
  code: string;
  status: string;
  evidenceCount: number;
  pdfSha256: string;
  manifestSha256: string;
  contentSha256: string;
  keyId: string;
  warnings: number;
  blockers: number;
  registeredTxId: string | null;
  verifyUrl: string;
}

describe('case dossier (P3.5)', () => {
  let d: Dossier;

  it('generates, stores, signs and registers a dossier', async () => {
    const r = await call('meera.investigator', 'POST', `/cases/${caseId}/dossiers`, {});
    expect(r.statusCode, r.body).toBe(201);
    d = r.json() as Dossier;
    expect(d.code).toMatch(/^LV-DOS-\d{4}-\d{4}$/);
    expect(d).toMatchObject({ status: 'REGISTERED', evidenceCount: 2 });
    expect(d.registeredTxId).toBeTruthy();
    // Missing capture metadata and integrity checks are flagged, so there are warnings to print.
    expect(d.warnings).toBeGreaterThan(0);
    const list = await call('meera.investigator', 'GET', `/cases/${caseId}/dossiers`);
    expect(list.json().items.map((x: Dossier) => x.id)).toEqual([d.id]);
  });

  it('the PDF matches its registered hash and prints the warnings and missing fields', async () => {
    const r = await call('meera.investigator', 'GET', `/dossiers/${d.id}/pdf`);
    expect(r.statusCode, r.body).toBe(200);
    expect(r.headers['content-type']).toBe('application/pdf');
    expect(r.headers['x-dossier-sha256']).toBe(d.pdfSha256);
    expect(sha(r.rawPayload)).toBe(d.pdfSha256);
    const text = r.rawPayload.toString('utf8');
    const model = JSON.parse(text.slice(text.indexOf('\n{') + 1, text.lastIndexOf('}') + 1)) as {
      compliance: { results: Array<{ ruleId: string; status: string; severity: string }> };
      evidence: Array<{ capturedAt: string | null; location: string | null }>;
      case: { title: string };
      dossier: { verifyUrl: string; contentSha256: string };
      findings: { confirmed: unknown[]; suggested: unknown[] };
    };
    const flags = model.compliance.results.filter((x) => x.status === 'FLAG');
    expect(flags.length).toBeGreaterThan(0);
    expect(flags.some((x) => x.ruleId === 'R-META-MISSING')).toBe(true);
    // Missing data stays missing (the template prints "capture time missing"), never inferred.
    expect(model.evidence.every((e) => e.capturedAt === null && e.location === null)).toBe(true);
    // Case text is carried as data; the renderer inserts it as text only.
    expect(model.case.title).toBe('Warehouse theft #include("x") *case*');
    expect(model.dossier.verifyUrl).toBe(d.verifyUrl);
    expect(model.dossier.contentSha256).toBe(d.contentSha256);

    const audit = await env.db.auditEvent.findMany({
      where: { resourceId: d.id },
      orderBy: { seq: 'asc' },
    });
    expect(audit.map((a) => a.action)).toEqual(
      expect.arrayContaining(['dossier.generate', 'KEY_RELEASE', 'dossier.downloadPdf']),
    );
    // Audit reasons carry hashes and codes only, never case text.
    expect(audit.every((a) => !String(a.reason ?? '').includes('Warehouse'))).toBe(true);
  });

  it('a recipient can verify the manifest: its hash is registered and its signature checks with the public key', async () => {
    const m = await call('meera.investigator', 'GET', `/dossiers/${d.id}/manifest`);
    expect(m.statusCode, m.body).toBe(200);
    const file = JSON.parse(m.body) as {
      manifest: { pdfSha256: string; items: Array<{ evidenceId: string; sha256: string }> };
      signature: { alg: string; kid: string; value: string };
    };
    const bytes = Buffer.from(canonicalize(file.manifest) ?? '', 'utf8');
    expect(sha(bytes)).toBe(d.manifestSha256);
    expect(file.manifest.pdfSha256).toBe(d.pdfSha256);
    expect(file.manifest.items.map((x) => x.evidenceId).sort()).toEqual([photo, video].sort());

    const keys = await env.app.inject({ method: 'GET', url: '/api/v1/public/keys' });
    const key = (keys.json().keys as Array<{ kid: string; publicKey: string; use: string }>).find(
      (k) => k.use === 'dossier',
    );
    expect(key?.kid).toBe(file.signature.kid);
    const pub = createPublicKey({
      key: Buffer.concat([
        Buffer.from('302a300506032b6570032100', 'hex'),
        Buffer.from(required(key, 'key').publicKey, 'base64url'),
      ]),
      format: 'der',
      type: 'spki',
    });
    expect(verify(null, bytes, pub, Buffer.from(file.signature.value, 'base64url'))).toBe(true);
    // A changed manifest no longer verifies.
    const forged = Buffer.from(bytes.toString().replace(d.pdfSha256, 'f'.repeat(64)));
    expect(verify(null, forged, pub, Buffer.from(file.signature.value, 'base64url'))).toBe(false);
  });

  it('the public QR check confirms the registered hashes against the ledger, without case content', async () => {
    const token = d.verifyUrl.split('/v/')[1] ?? '';
    const r = await env.app.inject({
      method: 'GET',
      url: `/api/v1/public/dossiers/verify/${token}`,
    });
    expect(r.statusCode, r.body).toBe(200);
    expect(r.json()).toMatchObject({
      kind: 'DOSSIER',
      code: d.code,
      pdfSha256: d.pdfSha256,
      manifestSha256: d.manifestSha256,
      evidenceCount: 2,
      ledger: { state: 'CONFIRMED' },
    });
    expect(r.body).not.toContain('Warehouse');
    // An evidence QR token is not a dossier token, and a tampered token is refused.
    const bad = await env.app.inject({
      method: 'GET',
      url: `/api/v1/public/dossiers/verify/${token.slice(0, -2)}AA`,
    });
    expect(bad.statusCode).toBe(404);
    // Ledger outage is reported as such, not as a mismatch.
    const ledger = env.app.get(LedgerPort) as MockLedger;
    ledger.down = true;
    const down = await env.app.inject({
      method: 'GET',
      url: `/api/v1/public/dossiers/verify/${token}`,
    });
    ledger.down = false;
    expect(down.json().ledger.state).toBe('UNAVAILABLE');
  });

  it('dossier content is write-once in the database', async () => {
    await expect(
      env.db.dossier.update({ where: { id: d.id }, data: { pdfSha256: 'a'.repeat(64) } }),
    ).rejects.toThrow(/write-once/);
    await expect(env.db.dossier.delete({ where: { id: d.id } })).rejects.toThrow(/permanent/);
  });

  it('policy: only case investigators/supervisors generate; others are refused and audited', async () => {
    for (const who of ['arjun.analyst', 'ravi.officer', 'rohan.supervisor', 'priya.court']) {
      const g = await call(who, 'POST', `/cases/${caseId}/dossiers`, {});
      expect(g.statusCode, `${who} generate`).toBe(403);
      const v = await call(who, 'GET', `/dossiers/${d.id}/pdf`);
      expect(v.statusCode, `${who} pdf`).toBe(403);
      const m = await call(who, 'GET', `/dossiers/${d.id}/manifest`);
      expect(m.statusCode, `${who} manifest`).toBe(403);
    }
    const denials = await env.db.auditEvent.count({
      where: { caseId, result: 'DENY', action: { in: ['dossier.generate', 'dossier.view'] } },
    });
    expect(denials).toBeGreaterThanOrEqual(12);
  });

  it('selected items only; items from another case are refused', async () => {
    const one = await call('meera.investigator', 'POST', `/cases/${caseId}/dossiers`, {
      evidenceIds: [video],
    });
    expect(one.statusCode, one.body).toBe(201);
    expect(one.json().evidenceCount).toBe(1);
    const other = (
      await call('meera.investigator', 'POST', '/cases', {
        title: 'Other',
        policeStation: 'Mandi PS',
        offenceSections: [],
      })
    ).json().id as string;
    const bad = await call('meera.investigator', 'POST', `/cases/${other}/dossiers`, {
      evidenceIds: [video],
    });
    expect(bad.statusCode).toBe(400);
    expect(bad.json().code).toBe('VALIDATION_FAILED');
    const empty = await call('meera.investigator', 'POST', `/cases/${other}/dossiers`, {});
    expect(empty.statusCode).toBe(422);
    expect(empty.json().code).toBe('NO_EVIDENCE');
  });
});
