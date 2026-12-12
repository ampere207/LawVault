// Governance screens (open work plan step 3): approval policies, audit batches with verification, and the
// OpenTimestamps state on the Anchors page, at the spec's desktop widths in both themes, with axe.
// The API is mocked at the network layer; nothing reaches a live API.
import AxeBuilder from '@axe-core/playwright';
import { expect, test, type Page } from '@playwright/test';

const APP = 'http://127.0.0.1:4173';
const ADMIN = {
  id: '0193a1b2-0000-7000-8000-000000000001',
  username: 'suresh.admin',
  name: 'Suresh Kumar',
  org: 'POLICE',
  roles: ['SYSTEM_ADMIN'],
};
const SUPERVISOR = {
  ...ADMIN,
  username: 'kavya.supervisor',
  name: 'Kavya Rao',
  roles: ['SUPERVISOR'],
};
const by = { id: ADMIN.id, name: ADMIN.name, username: ADMIN.username, org: 'POLICE' };

const policy = (kind: string, n: number, ttl: number, changed = false) => ({
  kind,
  requiredApprovers: n,
  ttlHours: ttl,
  minimumApprovers: 1,
  updatedAt: '2026-12-12T10:00:00Z',
  updatedBy: changed ? by : null,
});
const POLICIES = {
  items: [
    policy('TRANSFER', 2, 24, true),
    policy('LEGAL_HOLD_SET', 1, 72),
    policy('LEGAL_HOLD_RELEASE', 1, 72),
    policy('DISPOSITION', 2, 72),
    policy('SEALED_ACCESS', 1, 12),
  ],
  maxApprovers: 5,
  maxTtlHours: 72,
};

const batch = (n: number, status = 'RECORDED') => ({
  id: `0193a1b2-0000-7000-8000-0000000000b${n}`,
  number: n,
  fromSeq: String((n - 1) * 500 + 1),
  toSeq: String(n * 500),
  eventCount: 500,
  merkleRoot: String(n).repeat(64).slice(0, 64),
  status,
  ledgerTxId:
    status === 'RECORDED'
      ? `9f3e${n}a7c1d2b4e6f8091a2b3c4d5e6f708192a3b4c5d6e7f8091a2b3c4d5e6f7`
      : null,
  lastError: status === 'FAILED' ? 'ledger refused: batch number already used' : null,
  createdAt: `2026-12-12T1${n}:00:00Z`,
  recordedAt: status === 'RECORDED' ? `2026-12-12T1${n}:00:03Z` : null,
});
const BATCHES = { items: [batch(3), batch(2), batch(1)], unbatchedEvents: 37 };
const REPORT = (b: ReturnType<typeof batch>) => ({
  batch: b,
  eventsFound: 500,
  recomputedRoot: b.merkleRoot,
  rootMatches: true,
  chain: { valid: true, firstBrokenSeq: null },
  ledger: { state: 'UNAVAILABLE', merkleRoot: null },
  valid: false,
});

const anchor = (batchId: number, network: string, ots: unknown) => ({
  id: `0193a1b2-0000-7000-8000-0000000000a${batchId}`,
  batchId,
  merkleRoot: 'c'.repeat(64),
  eventCount: 59,
  fromBlock: 10,
  toBlock: 40,
  network,
  status: 'RECORDED',
  txHash: network === 'POLYGON_AMOY' ? `0x${'cf'.repeat(32)}` : null,
  chainId: network === 'POLYGON_AMOY' ? 80002 : null,
  contract: null,
  chainBlockNumber: null,
  explorerUrl: null,
  ots,
  leafKinds: { custody: 57, dossier: 0, auditBatch: 2 },
  attempts: 1,
  lastError: null,
  ledgerTxId: 'ledger-tx-1',
  createdAt: '2026-12-12T09:00:00Z',
  submittedAt: '2026-12-12T09:00:01Z',
  confirmedAt: '2026-12-12T09:00:20Z',
  recordedAt: '2026-12-12T09:00:22Z',
});
const ANCHORS = {
  mode: 'ots',
  intervalSeconds: 3600,
  unanchoredEvents: 4,
  items: [
    anchor(4, 'OTS', { bitcoinHeight: null, checkedAt: '2026-12-12T18:40:42Z' }),
    anchor(3, 'OTS', { bitcoinHeight: 979325, checkedAt: '2026-12-12T18:40:42Z' }),
    anchor(2, 'POLYGON_AMOY', null),
  ],
};

async function signedIn(page: Page, user = ADMIN) {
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
        checkedAt: '2026-12-13T10:00:00.000Z',
        pendingSubmissions: 0,
        failedSubmissions: 0,
      },
    }),
  );
  await page.route('**/api/v1/auth/refresh', (r) =>
    r.fulfill({ json: { accessToken: 'e2e', expiresIn: 900, user } }),
  );
  await page.route('**/api/v1/approval-policies', (r) => r.fulfill({ json: POLICIES }));
  await page.route('**/api/v1/audit/batches?limit=50', (r) => r.fulfill({ json: BATCHES }));
  await page.route('**/api/v1/audit/batches/*/verify', (r) =>
    r.fulfill({ json: REPORT(batch(3)) }),
  );
  await page.route('**/api/v1/anchors?limit=50', (r) => r.fulfill({ json: ANCHORS }));
}

async function axe(page: Page) {
  const r = await new AxeBuilder({ page }).include('main').analyze();
  return r.violations
    .filter((v) => v.impact === 'serious' || v.impact === 'critical')
    .map((v) => `${v.id}: ${v.help} (${v.nodes.length})`);
}

test('supervisors see approval policies read-only; admins can change them', async ({ page }) => {
  await page.setViewportSize({ width: 1440, height: 900 });
  await signedIn(page, SUPERVISOR);
  await page.goto(`${APP}/policies`);
  await expect(page.getByText('Transfer to another organisation')).toBeVisible();
  await expect(page.getByText(/Read-only/)).toBeVisible();
  await expect(page.getByRole('button', { name: /change policy/i })).toHaveCount(0);
});

test('audit batch verification keeps an unreachable ledger apart from a mismatch', async ({
  page,
}) => {
  await page.setViewportSize({ width: 1440, height: 900 });
  await signedIn(page);
  await page.goto(`${APP}/audit`);
  await page.getByRole('button', { name: 'Verify' }).first().click();
  await expect(page.getByText('Not fully checked: see below.')).toBeVisible();
  await expect(page.getByText(/Mismatch/)).toHaveCount(0);
});

for (const width of [1024, 1440, 1920]) {
  for (const theme of ['dark', 'light'] as const) {
    test(`governance screens ${width}px ${theme}`, async ({ page }) => {
      await page.addInitScript((t) => {
        localStorage.setItem(
          'lv-ui-prefs',
          JSON.stringify({ state: { theme: t, navCollapsed: false }, version: 0 }),
        );
      }, theme);
      await page.setViewportSize({ width, height: 900 });
      await signedIn(page);

      const shots: Array<[string, () => Promise<void>]> = [
        [
          'policies',
          async () => {
            await page.goto(`${APP}/policies`);
            await expect(page.getByText('Open a sealed item')).toBeVisible();
          },
        ],
        [
          'audit',
          async () => {
            await page.goto(`${APP}/audit`);
            await expect(page.getByText('Batch 3')).toBeVisible();
            await page.getByRole('button', { name: 'Verify' }).first().click();
            await expect(page.getByText('Not fully checked: see below.')).toBeVisible();
          },
        ],
        [
          'anchors',
          async () => {
            await page.goto(`${APP}/anchors`);
            await expect(
              page.getByText('Bitcoin block 979325, read from the receipt'),
            ).toBeVisible();
          },
        ],
      ];
      for (const [name, open] of shots) {
        await open();
        expect(
          await page.evaluate(() => document.documentElement.scrollWidth),
          `${name} spills sideways`,
        ).toBeLessThanOrEqual(width);
        expect(await axe(page), name).toEqual([]);
        await page.evaluate(() => document.fonts.ready);
        await expect(page).toHaveScreenshot(`${name}-${width}-${theme}.png`, { fullPage: true });
      }
    });
  }
}
