// Browser review of screens never checked at the spec's desktop widths: the case Dossier, Graph and Screening flags
// tabs, and the Anchors and Storage pages. The API is mocked at the network layer; every value is synthetic.
import AxeBuilder from '@axe-core/playwright';
import { expect, test, type Page } from '@playwright/test';

const APP = 'http://127.0.0.1:4173';
const CASE_ID = '0193a1b2-0000-7000-8000-00000000c001';
const EV = (n: number) => `0193a1b2-0000-7000-8000-00000000e00${n}`;
const DOS_ID = '0193a1b2-0000-7000-8000-00000000d001';
const user = (id: string, username: string, name: string, roles: string[]) => ({
  id,
  username,
  name,
  org: 'POLICE',
  roles,
});
const MEERA = user('0193a1b2-0000-7000-8000-000000000002', 'meera.investigator', 'Meera Iyer', [
  'INVESTIGATOR',
]);
const KAVYA = user('0193a1b2-0000-7000-8000-000000000004', 'kavya.supervisor', 'Kavya Rao', [
  'SUPERVISOR',
]);
const ref = (u: typeof MEERA) => ({ id: u.id, name: u.name, username: u.username, org: u.org });

const DETAIL = {
  id: CASE_ID,
  code: 'LV-CASE-2026-0001',
  title: 'Theft at Koramangala 5th Block',
  status: 'UNDER_INVESTIGATION',
  sensitivity: 'NORMAL',
  org: 'POLICE',
  policeStation: 'Koramangala PS',
  firNumber: '0142/2026',
  offenceSections: ['BNS 303(2)'],
  lead: ref(MEERA),
  myRole: 'LEAD',
  evidenceCount: 3,
  createdAt: '2026-12-01T04:30:00Z',
  updatedAt: '2026-12-03T06:00:00Z',
  description: 'Two-wheeler theft reported near the market.',
  can: {
    manageMembers: true,
    upload: true,
    edit: true,
    viewCompliance: true,
    generateDossier: true,
  },
};

const DOSSIER = {
  id: DOS_ID,
  code: 'LV-DOS-2026-0001',
  caseId: CASE_ID,
  status: 'REGISTERED',
  evidenceCount: 3,
  ruleSet: 'compliance-2026.12.1',
  generator: 'lawvault-dossier/1.0.0',
  contentSha256: 'c'.repeat(64),
  pdfSha256: '9f2c4e7a1b3d5f60718293a4b5c6d7e8f90a1b2c3d4e5f60718293a4b5c6d7e8',
  pdfSize: 184320,
  manifestSha256: 'b'.repeat(64),
  keyId: 'abcd1234abcd1234',
  signerCertSha256: 'd'.repeat(64),
  blockers: 0,
  warnings: 2,
  tsa: null,
  registeredTxId: 'tx-123',
  registeredAt: '2026-12-08T09:00:00Z',
  createdBy: ref(MEERA),
  createdAt: '2026-12-08T09:00:00Z',
  verifyUrl: 'http://localhost:4174/v/token',
};

const node = (id: string, type: string, label: string) => ({ id, type, label, props: {} });
const edge = (id: string, type: string, source: string, target: string, provenance: string) => ({
  id,
  type,
  source,
  target,
  provenance,
  props: { source: 'fixture' },
});
const GRAPH = {
  caseId: CASE_ID,
  nodes: [
    node(EV(1), 'EVIDENCE', 'LV-EV-2026-000001'),
    node(EV(2), 'EVIDENCE', 'LV-EV-2026-000002'),
    node(EV(3), 'EVIDENCE', 'LV-EV-2026-000003'),
    node('dev-1', 'DEVICE', 'Phone · Pixel 7'),
    node('loc-1', 'LOCATION', 'Gate 2, 5th Block market'),
    node('ent-1', 'ENTITY', 'KA-01-AB-1234'),
  ],
  edges: [
    edge('e1', 'CAPTURED_BY', EV(1), 'dev-1', 'OBSERVED'),
    edge('e2', 'CAPTURED_BY', EV(2), 'dev-1', 'OBSERVED'),
    edge('e3', 'AT', EV(1), 'loc-1', 'OBSERVED'),
    edge('e4', 'MENTIONS', EV(3), 'ent-1', 'ALGORITHMIC'),
    edge('e5', 'TEMPORAL_NEAR', EV(1), EV(2), 'ALGORITHMIC'),
    edge('e6', 'CORRELATED', EV(2), EV(3), 'HUMAN_CONFIRMED'),
  ],
  chains: [
    {
      id: 'chain-1',
      community: 0,
      label: 'Gate 2, 14:02–14:31',
      start: '2026-12-03T08:32:00Z',
      end: '2026-12-03T09:01:00Z',
      confidence: 0.71,
      untimed: [],
      steps: [
        {
          evidenceId: EV(1),
          code: 'LV-EV-2026-000001',
          time: '2026-12-03T08:32:00Z',
          flags: [],
          via: null,
        },
        {
          evidenceId: EV(2),
          code: 'LV-EV-2026-000002',
          time: '2026-12-03T08:40:00Z',
          flags: [],
          via: {
            suggestionId: null,
            relation: 'TEMPORAL_NEAR',
            status: 'SUGGESTED',
            confidence: 0.64,
            reasons: ['8 min apart', 'same device'],
          },
        },
        {
          evidenceId: EV(3),
          code: 'LV-EV-2026-000003',
          time: '2026-12-03T09:01:00Z',
          flags: ['no location recorded'],
          via: {
            suggestionId: 's-1',
            relation: 'CORRELATED',
            status: 'CONFIRMED',
            confidence: 0.82,
            reasons: ['same plate in OCR text', 'confirmed by Meera Iyer'],
          },
        },
      ],
    },
  ],
};

const anomaly = (n: number, kind: string, status: string, summary: string, score: number) => ({
  id: `0193a1b2-0000-7000-8000-0000000000f${n}`,
  caseId: CASE_ID,
  evidence: { id: EV(n), code: `LV-EV-2026-00000${n}`, title: `Item ${n}`, mediaType: 'IMAGE' },
  kind,
  rule: kind === 'ELA_SUSPECT' ? 'ela.v1' : 'metadata.v1',
  score,
  summary,
  details: {},
  limitations: 'Screening signal only; recompression and editing apps can trigger it.',
  engine: 'lawvault-screening',
  modelVersion: '1.0.0',
  jobId: null,
  status,
  reviewNote: null,
  reviewedBy: null,
  reviewedAt: null,
  createdAt: '2026-12-03T10:00:00Z',
});
const ANOMALIES = {
  items: [
    anomaly(
      1,
      'ELA_SUSPECT',
      'OPEN',
      'Error-level pattern differs in one region; flagged for review.',
      0.62,
    ),
    anomaly(
      2,
      'METADATA_INCONSISTENT',
      'ESCALATED',
      'EXIF capture time is 3 h after the upload time; flagged for review.',
      0.9,
    ),
  ],
  counts: { open: 2, reviewed: 0 },
};

const TX = `0x${'cf'.repeat(32)}`;
const anchor = (batchId: number, status: string, extra: Record<string, unknown> = {}) => ({
  id: `0193a1b2-0000-7000-8000-0000000000a${batchId}`,
  batchId,
  merkleRoot: `${batchId}`.repeat(64).slice(0, 64),
  eventCount: 12 + batchId,
  fromBlock: batchId * 10,
  toBlock: batchId * 10 + 9,
  network: 'POLYGON_AMOY',
  status,
  txHash: TX,
  chainId: 80002,
  contract: `0x${'51'.repeat(20)}`,
  chainBlockNumber: 1234 + batchId,
  explorerUrl: `https://amoy.polygonscan.com/tx/${TX}`,
  attempts: 1,
  lastError: null,
  ledgerTxId: `ledger-tx-${batchId}`,
  createdAt: '2026-12-08T09:00:00Z',
  submittedAt: '2026-12-08T09:00:01Z',
  confirmedAt: '2026-12-08T09:00:20Z',
  recordedAt: '2026-12-08T09:00:22Z',
  ...extra,
});
const ANCHORS = {
  mode: 'amoy',
  intervalSeconds: 3600,
  unanchoredEvents: 4,
  items: [
    anchor(3, 'RECORDED'),
    anchor(2, 'FAILED', {
      lastError: 'RPC timeout after 3 attempts',
      attempts: 3,
      recordedAt: null,
    }),
    anchor(1, 'RECORDED'),
  ],
};

const copy = (id: string, backend: string, state: string, recoverable: boolean, n: number) => ({
  id,
  evidenceId: EV(n),
  evidenceCode: `LV-EV-2026-00000${n}`,
  backend,
  isPrimary: backend === 'IPFS',
  state,
  stateSince: '2026-12-08T09:00:00Z',
  lastCheckedAt: '2026-12-08T09:10:00Z',
  lastVerifiedAt: null,
  recoverable,
  pendingRecoveryId: null,
});
const scan = (kind: string, at: string, changed: number) => ({
  id: `0193a1b2-0000-7000-8000-00000000050${changed}`,
  kind,
  trigger: 'SCHEDULED',
  startedAt: at,
  finishedAt: at,
  objects: 424,
  healthy: 419,
  unavailable: 2,
  missing: 1,
  corrupt: 1,
  changed,
  durationMs: 1840,
});
const RESILIENCE = {
  grid: [
    { backend: 'IPFS', healthy: 210, unavailable: 2, missing: 0, corrupt: 0 },
    { backend: 'S3', healthy: 209, unavailable: 0, missing: 1, corrupt: 1 },
  ],
  lastAvailabilityScan: scan('AVAILABILITY', '2026-12-08T09:10:00Z', 1),
  lastIntegrityScan: scan('INTEGRITY', '2026-12-08T03:00:00Z', 0),
  intervals: { availabilitySeconds: 900, integritySeconds: 86400 },
  problems: [
    copy('c-a', 'IPFS', 'UNAVAILABLE', false, 1),
    copy('c-b', 'S3', 'MISSING', true, 2),
    copy('c-c', 'S3', 'CORRUPT', true, 3),
  ],
  recoveries: [],
};

async function signedIn(page: Page, who: typeof MEERA) {
  // Anything not mocked below answers 404, so no request reaches a live API.
  await page.route('**/api/v1/**', (r) =>
    r.fulfill({
      status: 404,
      contentType: 'application/problem+json',
      json: { type: 'about:blank', title: 'Not found', status: 404, code: 'NOT_FOUND' },
    }),
  );
  await page.route('**/api/v1/ledger/status', (r) =>
    r.fulfill({
      json: {
        mode: 'fabric',
        state: 'CONNECTED',
        channel: 'evidence-channel',
        checkedAt: '2026-12-03T10:00:00.000Z',
        pendingSubmissions: 0,
        failedSubmissions: 0,
      },
    }),
  );
  await page.route('**/api/v1/auth/refresh', (r) =>
    r.fulfill({ json: { accessToken: 'e2e', expiresIn: 900, user: who } }),
  );
  await page.route(`**/api/v1/cases/${CASE_ID}`, (r) => r.fulfill({ json: DETAIL }));
  await page.route(`**/api/v1/cases/${CASE_ID}/evidence**`, (r) =>
    r.fulfill({ json: { items: [], nextCursor: null } }),
  );
  await page.route(`**/api/v1/cases/${CASE_ID}/dossiers`, (r) =>
    r.fulfill({ json: { items: [DOSSIER] } }),
  );
  await page.route(`**/api/v1/cases/${CASE_ID}/graph`, (r) => r.fulfill({ json: GRAPH }));
  await page.route(`**/api/v1/cases/${CASE_ID}/anomalies**`, (r) => r.fulfill({ json: ANOMALIES }));
  await page.route('**/api/v1/anchors**', (r) => r.fulfill({ json: ANCHORS }));
  await page.route('**/api/v1/admin/resilience', (r) => r.fulfill({ json: RESILIENCE }));
}

type Screen = {
  name: string;
  who: typeof MEERA;
  open: (page: Page) => Promise<void>;
  mask?: (page: Page) => ReturnType<Page['locator']>[];
};

const caseTab = (tab: string, ready: string) => async (page: Page) => {
  await page.goto(`${APP}/cases/${CASE_ID}`);
  await page.getByRole('tab', { name: tab }).click();
  await expect(page.getByText(ready).first()).toBeVisible();
};

const SCREENS: Screen[] = [
  { name: 'dossier', who: MEERA, open: caseTab('Dossier', 'LV-DOS-2026-0001') },
  {
    name: 'graph',
    who: MEERA,
    open: caseTab('Graph', 'Candidate event chains'),
    // Force-directed layout is not pixel-stable; the chain list below it is.
    mask: (page) => [page.getByRole('img', { name: /Evidence graph/ })],
  },
  {
    name: 'flags',
    who: MEERA,
    open: caseTab('Screening flags', 'Error-level pattern differs'),
  },
  {
    name: 'anchors',
    who: KAVYA,
    open: async (page) => {
      await page.goto(`${APP}/anchors`);
      await expect(page.getByText('Batch 3')).toBeVisible();
    },
  },
  {
    name: 'storage',
    who: KAVYA,
    open: async (page) => {
      await page.goto(`${APP}/resilience`);
      await expect(page.getByRole('region', { name: 'Copies needing attention' })).toBeVisible();
    },
  },
];

test('screens keep the truth levels apart and name problems plainly', async ({ page }) => {
  await page.setViewportSize({ width: 1440, height: 900 });
  await signedIn(page, MEERA);
  await caseTab('Screening flags', 'Error-level pattern differs')(page);
  await expect(page.getByText(/flagged for review/).first()).toBeVisible();
  await signedIn(page, KAVYA);
  await page.goto(`${APP}/resilience`);
  const list = page.getByRole('region', { name: 'Copies needing attention' });
  await expect(list.getByText('Unavailable')).toBeVisible();
  await expect(list.getByText('Missing')).toBeVisible();
  await expect(list.getByText('Hash mismatch')).toBeVisible();
});

for (const s of SCREENS) {
  for (const width of [1024, 1440, 1920]) {
    for (const theme of ['dark', 'light'] as const) {
      test(`${s.name} ${width}px ${theme}`, async ({ page }) => {
        await page.addInitScript((t) => {
          localStorage.setItem(
            'lv-ui-prefs',
            JSON.stringify({ state: { theme: t, navCollapsed: false }, version: 0 }),
          );
        }, theme);
        await page.setViewportSize({ width, height: 900 });
        await signedIn(page, s.who);
        await s.open(page);
        expect(await page.evaluate(() => document.documentElement.scrollWidth)).toBeLessThanOrEqual(
          width,
        );
        await page.evaluate(() => document.fonts.ready);
        // The shell scrolls inside its main column; the page itself must not grow past the window.
        const page_ = await page.evaluate(() => ({
          height: document.documentElement.scrollHeight,
          escaping: [...document.body.querySelectorAll('*')]
            .filter((el) => ['absolute', 'fixed'].includes(getComputedStyle(el).position))
            .filter((el) => el.getBoundingClientRect().bottom > window.innerHeight + 1)
            .map((el) => `${el.tagName.toLowerCase()}.${String(el.className).slice(0, 60)}`)
            .slice(0, 5),
        }));
        expect(page_.height, page_.escaping.join(' | ')).toBeLessThanOrEqual(900);
        await expect(page).toHaveScreenshot(`${s.name}-${width}-${theme}.png`, {
          fullPage: true,
          ...(s.mask ? { mask: s.mask(page) } : {}),
        });
      });
    }
  }

  test(`axe: ${s.name}`, async ({ page }) => {
    await page.setViewportSize({ width: 1440, height: 900 });
    await signedIn(page, s.who);
    await s.open(page);
    const r = await new AxeBuilder({ page }).analyze();
    expect(
      r.violations.map((v) => `${v.id}: ${v.nodes.map((n) => n.target.join(' ')).join(', ')}`),
    ).toEqual([]);
  });
}
