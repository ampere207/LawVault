// Cases list, case workspace and evidence detail (P1.2) with the API mocked at the network layer.
import AxeBuilder from '@axe-core/playwright';
import { expect, test, type Page } from '@playwright/test';
import { createHash } from 'node:crypto';
import { deflateSync } from 'node:zlib';

// Top-bar ledger indicator (P1.8): a fixed, connected status so screenshots stay stable.
test.beforeEach(async ({ page }) => {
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
});

const APP = 'http://127.0.0.1:4173';

const MEERA = {
  id: '0193a1b2-0000-7000-8000-000000000002',
  username: 'meera.investigator',
  name: 'Meera Iyer',
  org: 'POLICE',
  roles: ['INVESTIGATOR'],
};
const CASE_ID = '0193a1b2-0000-7000-8000-00000000c001';
const EV_ID = '0193a1b2-0000-7000-8000-00000000e001';
const SHA = '9f2c4e7a1b3d5f60718293a4b5c6d7e8f90a1b2c3d4e5f60718293a4b5c6d7e8';
const lead = { id: MEERA.id, name: MEERA.name, username: MEERA.username, org: 'POLICE' };

const SUMMARY = {
  id: CASE_ID,
  code: 'LV-CASE-2026-0001',
  title: 'Theft at Koramangala 5th Block',
  status: 'UNDER_INVESTIGATION',
  sensitivity: 'NORMAL',
  org: 'POLICE',
  policeStation: 'Koramangala PS',
  firNumber: '0142/2026',
  offenceSections: ['BNS 303(2)'],
  lead,
  myRole: 'LEAD',
  evidenceCount: 1,
  createdAt: '2026-12-01T04:30:00Z',
  updatedAt: '2026-12-03T06:00:00Z',
};
const DETAIL = {
  ...SUMMARY,
  description: 'Two-wheeler theft reported near the market.',
  can: { manageMembers: true, upload: true, edit: true },
};
const EVIDENCE = {
  id: EV_ID,
  code: 'LV-EV-2026-000001',
  caseId: CASE_ID,
  title: 'CCTV still, gate 2',
  mediaType: 'IMAGE',
  mimeType: 'image/jpeg',
  sizeBytes: 482113,
  sha256: SHA,
  originalFilename: 'gate2-0412.jpg',
  sensitivity: 'NORMAL',
  status: 'RECEIVED',
  integrity: 'VERIFIED',
  lastVerifiedAt: '2026-12-03T06:00:00Z',
  source: 'WEB_UPLOAD',
  onLedger: false,
  holderOrg: 'POLICE',
  uploadedBy: lead,
  createdAt: '2026-12-03T06:00:00Z',
};
const EV_DETAIL = {
  ...EVIDENCE,
  description: null,
  caseCode: SUMMARY.code,
  caseStatus: SUMMARY.status,
  metadata: {
    capturedAt: null,
    receivedAt: { value: '2026-12-03T06:00:00Z', source: 'SERVER', uncertaintySec: null },
    location: null,
    missingFields: ['capturedAt', 'location'],
    userNotes: null,
    contentType: { detected: 'image/jpeg', agrees: true },
  },
  storage: [
    {
      backend: 'IPFS',
      isPrimary: true,
      locator: 'bafybeigiqh2zqn6waktx656q4bmodbbmjxigzhdwljcnmlbmzcgcuk5tbi',
      ciphertextSha256: SHA,
      state: 'HEALTHY',
      lastVerifiedAt: '2026-12-03T06:00:00Z',
    },
    {
      backend: 'S3',
      isPrimary: false,
      locator: `sha256/${SHA}/0193a1b2-0000-7000-8000-00000000s001.lvenc`,
      ciphertextSha256: SHA,
      state: 'HEALTHY',
      lastVerifiedAt: '2026-12-03T06:00:00Z',
    },
  ],
  recentChecks: [],
  malwareScan: {
    result: 'CLEAN',
    engine: 'ClamAV 1.4.7/28203/Sun Dec  6 06:28:47 2026',
    signature: null,
    reason: null,
    trigger: 'INGEST',
    scannedAt: '2026-12-04T10:00:05Z',
    review: null,
    blocked: false,
  },
  can: { viewContent: true, verify: true, reviewMalware: false },
};

const TX = (n: number) =>
  `${n}`.repeat(4) + 'c024062d61b1f0e2d3c4b5a69788f7e6d5c4b3a2f1e0d9c8b7a6f5e4d3c2';
const FSL_USER = {
  id: '0193a1b2-0000-7000-8000-000000000005',
  name: 'Arjun Shetty',
  username: 'arjun.analyst',
  org: 'FSL',
};
const CUSTODY = {
  evidenceId: EV_ID,
  status: 'TRANSFER_PENDING',
  onLedger: true,
  holderOrg: 'POLICE',
  holder: lead,
  pending: { seq: 2, kind: 'TRANSFER', toOrg: 'FSL', toUser: FSL_USER },
  events: [
    {
      seq: 1,
      type: 'REGISTERED',
      actorOrg: 'POLICE',
      actor: lead,
      actorRole: 'INVESTIGATOR',
      fromOrg: null,
      toOrg: 'POLICE',
      toUser: null,
      reason: null,
      refSeq: null,
      ledgerTxId: TX(1),
      blockNumber: '8',
      occurredAt: '2026-12-03T06:00:02Z',
    },
    {
      seq: 2,
      type: 'TRANSFER_INITIATED',
      actorOrg: 'POLICE',
      actor: lead,
      actorRole: 'INVESTIGATOR',
      fromOrg: 'POLICE',
      toOrg: 'FSL',
      toUser: FSL_USER,
      reason: 'Send for image examination',
      refSeq: null,
      ledgerTxId: TX(2),
      blockNumber: '9',
      occurredAt: '2026-12-03T06:10:00Z',
    },
  ],
  queued: [],
  can: { initiateTransfer: false, accept: false, reject: false, cancel: true },
};

async function signedIn(page: Page, roles = MEERA.roles) {
  await page.route('**/api/v1/auth/refresh', (r) =>
    r.fulfill({ json: { accessToken: 'e2e', expiresIn: 900, user: { ...MEERA, roles } } }),
  );
  await page.route('**/api/v1/cases', (r) => r.fulfill({ json: { items: [SUMMARY] } }));
  await page.route(`**/api/v1/cases/${CASE_ID}`, (r) => r.fulfill({ json: DETAIL }));
  await page.route(`**/api/v1/cases/${CASE_ID}/evidence**`, (r) =>
    r.fulfill({ json: { items: [EVIDENCE], nextCursor: null } }),
  );
  await page.route(`**/api/v1/cases/${CASE_ID}/members`, (r) =>
    r.fulfill({
      json: {
        items: [
          { user: lead, roles: ['INVESTIGATOR'], caseRole: 'LEAD', addedAt: SUMMARY.createdAt },
        ],
      },
    }),
  );
  await page.route(`**/api/v1/evidence/${EV_ID}`, (r) => r.fulfill({ json: EV_DETAIL }));
  await page.route(`**/api/v1/evidence/${EV_ID}/custody`, (r) => r.fulfill({ json: CUSTODY }));
  await page.route('**/api/v1/custody/inbox', (r) =>
    r.fulfill({
      json: {
        incoming: [],
        holding: [{ evidence: EVIDENCE, caseCode: SUMMARY.code, pending: null }],
      },
    }),
  );
}

test.beforeEach(async ({ page }) => {
  await page.setViewportSize({ width: 1440, height: 900 });
});

test('cases list links into the case workspace with evidence and members', async ({ page }) => {
  await signedIn(page);
  await page.goto(`${APP}/cases`);
  await expect(page.getByRole('button', { name: 'New case' })).toBeVisible();
  await page.getByRole('link', { name: /Theft at Koramangala/ }).click();
  await expect(page.getByRole('heading', { name: SUMMARY.title })).toBeVisible();
  await expect(page.getByText('Drop files here to add them as evidence')).toBeVisible();
  await expect(page.getByRole('article', { name: /LV-EV-2026-000001/ })).toBeVisible();
  await page.getByRole('tab', { name: 'Members' }).click();
  await expect(page.getByRole('list', { name: 'Case members' })).toContainText('Meera Iyer');
});

test('evidence detail says honestly that it is not yet on the ledger', async ({ page }) => {
  await signedIn(page);
  await page.goto(`${APP}/evidence/${EV_ID}`);
  await expect(page.getByRole('heading', { name: 'CCTV still, gate 2' })).toBeVisible();
  await expect(page.getByText('Not yet on ledger')).toBeVisible();
  await expect(page.getByText('Primary · private IPFS')).toBeVisible();
  await expect(page.getByRole('button', { name: /View and verify/ })).toBeVisible();
});

test('a declared type that does not match the bytes is shown as an observed mismatch', async ({
  page,
}) => {
  await signedIn(page);
  await page.route(`**/api/v1/evidence/${EV_ID}`, (r) =>
    r.fulfill({
      json: {
        ...EV_DETAIL,
        metadata: { ...EV_DETAIL.metadata, contentType: { detected: 'image/png', agrees: false } },
      },
    }),
  );
  await page.goto(`${APP}/evidence/${EV_ID}`);
  await expect(
    page.getByRole('note').filter({ hasText: 'bytes look like image/png' }),
  ).toContainText('kept exactly as received');
});

/** A small valid PNG (gradient), so the preview renders real pixels under the watermark. */
function png(w: number, h: number) {
  const crc = (buf: Buffer) => {
    let c = ~0;
    for (const b of buf) {
      c ^= b;
      for (let k = 0; k < 8; k++) c = (c >>> 1) ^ (0xedb88320 & -(c & 1));
    }
    return ~c >>> 0;
  };
  const chunk = (type: string, data: Buffer) => {
    const t = Buffer.from(type, 'ascii');
    const len = Buffer.alloc(4);
    len.writeUInt32BE(data.length);
    const sum = Buffer.alloc(4);
    sum.writeUInt32BE(crc(Buffer.concat([t, data])));
    return Buffer.concat([len, t, data, sum]);
  };
  const ihdr = Buffer.alloc(13);
  ihdr.writeUInt32BE(w, 0);
  ihdr.writeUInt32BE(h, 4);
  ihdr.set([8, 2, 0, 0, 0], 8);
  const rows = Buffer.alloc((w * 3 + 1) * h);
  for (let y = 0; y < h; y++)
    for (let x = 0; x < w; x++) {
      const o = y * (w * 3 + 1) + 1 + x * 3;
      rows[o] = 40 + Math.round((x / w) * 120);
      rows[o + 1] = 60 + Math.round((y / h) * 100);
      rows[o + 2] = 90;
    }
  return Buffer.concat([
    Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]),
    chunk('IHDR', ihdr),
    chunk('IDAT', deflateSync(rows)),
    chunk('IEND', Buffer.alloc(0)),
  ]);
}

test('a sealed image preview carries the viewer watermark from the server', async ({ page }) => {
  const bytes = png(480, 300);
  const sha256 = createHash('sha256').update(bytes).digest('hex');
  const mark = 'Meera Iyer (meera.investigator) · 2026-12-12 09:30 UTC · ref req-7f3a';
  await signedIn(page);
  await page.route(`**/api/v1/evidence/${EV_ID}`, (r) =>
    r.fulfill({
      json: {
        ...EV_DETAIL,
        sensitivity: 'SEALED',
        mediaType: 'IMAGE',
        mimeType: 'image/png',
        sizeBytes: bytes.length,
        sha256,
      },
    }),
  );
  await page.route(`**/api/v1/evidence/${EV_ID}/content`, (r) =>
    r.fulfill({
      status: 200,
      body: bytes,
      headers: {
        'content-type': 'image/png',
        'x-evidence-sha256': sha256,
        'x-served-from': 'IPFS',
        'x-lv-watermark': encodeURIComponent(mark),
      },
    }),
  );
  await page.goto(`${APP}/evidence/${EV_ID}`);
  await page.getByRole('button', { name: /View and verify/ }).click();
  await expect(page.getByText(/Sealed item: the preview is marked/)).toContainText(mark);
  const overlay = page.getByTestId('watermark');
  await expect(overlay).toBeVisible();
  await expect(overlay).toContainText(mark);
  const r = await new AxeBuilder({ page }).analyze();
  expect(r.violations.map((v) => v.id)).toEqual([]);
  await page.evaluate(() => document.fonts.ready);
  await expect(page.getByRole('img', { name: EV_DETAIL.title }).locator('..')).toHaveScreenshot(
    'sealed-watermark.png',
  );
});

test('custody chain shows ledger events, the pending transfer and a ledger receipt', async ({
  page,
}) => {
  await signedIn(page);
  await page.goto(`${APP}/evidence/${EV_ID}`);
  const chain = page.getByRole('list', { name: 'Chain of custody' });
  await expect(chain).toContainText('Registered');
  await expect(chain).toContainText('Transfer initiated');
  await expect(page.getByText(/waiting for the recipient to accept/)).toContainText('Arjun Shetty');
  await expect(page.getByRole('button', { name: 'Cancel transfer' })).toBeVisible();
  await expect(page.getByRole('button', { name: 'Accept custody' })).toHaveCount(0);
  await expect(
    page.getByRole('figure', { name: /Ledger receipt: Transfer initiated/ }),
  ).toContainText('9');
});

test('custody inbox lists held evidence', async ({ page }) => {
  await signedIn(page);
  await page.goto(`${APP}/custody`);
  await expect(page.getByRole('heading', { name: 'Waiting for you (0)' })).toBeVisible();
  await expect(page.getByRole('link', { name: /CCTV still, gate 2/ })).toBeVisible();
});

test('field officers cannot open cases and admins are told why', async ({ page }) => {
  await signedIn(page, ['SYSTEM_ADMIN']);
  await page.goto(`${APP}/cases`);
  await expect(
    page.getByRole('heading', { name: 'Not available to administrators' }),
  ).toBeVisible();
});

test('a forbidden case shows the permission-denied state', async ({ page }) => {
  await signedIn(page);
  await page.route(`**/api/v1/cases/${CASE_ID}`, (r) =>
    r.fulfill({
      status: 403,
      contentType: 'application/problem+json',
      json: {
        type: 'about:blank',
        title: 'Not allowed',
        status: 403,
        code: 'FORBIDDEN',
        reason: 'NOT_CASE_MEMBER',
      },
    }),
  );
  await page.goto(`${APP}/cases/${CASE_ID}`);
  await expect(page.getByRole('heading', { name: 'You don’t have access' })).toBeVisible();
});

for (const theme of ['dark', 'light'] as const) {
  test(`case workspace and evidence detail 1440px ${theme}`, async ({ page }) => {
    await page.addInitScript((t) => {
      localStorage.setItem(
        'lv-ui-prefs',
        JSON.stringify({ state: { theme: t, navCollapsed: false }, version: 0 }),
      );
    }, theme);
    await signedIn(page);
    await page.goto(`${APP}/cases/${CASE_ID}`);
    await expect(page.getByRole('article', { name: /LV-EV-2026-000001/ })).toBeVisible();
    await page.evaluate(() => document.fonts.ready);
    await expect(page).toHaveScreenshot(`case-1440-${theme}.png`);
    await page.goto(`${APP}/evidence/${EV_ID}`);
    await expect(page.getByText('Not yet on ledger')).toBeVisible();
    await page.evaluate(() => document.fonts.ready);
    await expect(page).toHaveScreenshot(`evidence-1440-${theme}.png`);
  });
}

for (const path of ['/cases', `/cases/${CASE_ID}`, `/evidence/${EV_ID}`, '/custody']) {
  test(`axe: ${path}`, async ({ page }) => {
    await signedIn(page);
    await page.goto(`${APP}${path}`);
    await page.getByRole('heading', { level: 1 }).first().waitFor();
    const r = await new AxeBuilder({ page }).analyze();
    expect(
      r.violations.map((v) => `${v.id}: ${v.nodes.map((n) => n.target.join(' ')).join(', ')}`),
    ).toEqual([]);
  });
}
