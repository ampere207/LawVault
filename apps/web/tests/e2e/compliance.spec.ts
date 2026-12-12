// P3.4 screens (case Compliance tab, evidence s.63 certificate panel) at the spec's desktop widths, with axe.
// The API is mocked at the network layer. The certificate lines below are an abridged placeholder, NOT the text
// of the BSA Schedule (the real template comes from the registered Gazette file through the API).
import AxeBuilder from '@axe-core/playwright';
import { expect, test, type Page } from '@playwright/test';

const APP = 'http://127.0.0.1:4173';
const CASE_ID = '0193a1b2-0000-7000-8000-00000000c001';
const EV_ID = '0193a1b2-0000-7000-8000-00000000e001';
const TASK_ID = '0193a1b2-0000-7000-8000-00000000a001';
const SHA = '9f2c4e7a1b3d5f60718293a4b5c6d7e8f90a1b2c3d4e5f60718293a4b5c6d7e8';
const MEERA = {
  id: '0193a1b2-0000-7000-8000-000000000002',
  username: 'meera.investigator',
  name: 'Meera Iyer',
  org: 'POLICE',
  roles: ['INVESTIGATOR'],
};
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
  can: {
    manageMembers: true,
    upload: true,
    edit: true,
    viewCompliance: true,
    generateDossier: true,
  },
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
  onLedger: true,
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
  storage: [],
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

const ref = (citation: string, act: string, section: string, title: string | null) => ({
  citation,
  act,
  section,
  subsection: null,
  title,
  inCorpus: title !== null,
  sourceKey: title ? `${act.toLowerCase()}-2023` : null,
  versionNote: title ? 'As enacted' : null,
});

const REPORT = {
  caseId: CASE_ID,
  ruleSet: 'compliance-2026.12.1',
  evaluatedAt: '2026-12-08T09:00:00Z',
  summary: { blockers: 1, warnings: 2, info: 0, notEvaluated: 1, passed: 2 },
  notice:
    'Procedural flags for review by the investigating officer and counsel. Not a finding of admissibility.',
  results: [
    {
      ruleId: 'R-INT-FAIL',
      title: 'Failed integrity checks',
      severity: 'BLOCKER',
      status: 'FLAG',
      legalRef: null,
      message: 'Items whose last integrity check did not match the registered fingerprint.',
      remediation: 'Escalate to the supervisor; do not replace the stored copy.',
      findings: [
        { evidenceIds: [EV_ID], taskIds: [], detail: 'LV-EV-2026-000001: hash mismatch on 3 Dec' },
      ],
      verifiedByCounsel: false,
    },
    {
      ruleId: 'R-BNSS105',
      title: 'Audio-video recording of search and seizure',
      severity: 'WARN',
      status: 'FLAG',
      legalRef: ref('BNSS §105', 'BNSS', '105', 'Recording of search and seizure (stored title)'),
      message: 'Completed search/seizure tasks with no video item linked as the recording.',
      remediation: 'Link the recording to the task, or record why none exists.',
      findings: [
        {
          evidenceIds: [],
          taskIds: [TASK_ID],
          detail: 'Task "Search the godown": 1 item(s) linked, none of them video',
        },
      ],
      verifiedByCounsel: false,
    },
    {
      ruleId: 'R-CUSTODY-GAP',
      title: 'Gap in the chain of custody',
      severity: 'WARN',
      status: 'FLAG',
      legalRef: null,
      message: 'A transfer was not accepted within 48 hours.',
      remediation: 'Ask the recipient to accept or reject it.',
      findings: [{ evidenceIds: [EV_ID], taskIds: [], detail: 'LV-EV-2026-000001: 61 h pending' }],
      verifiedByCounsel: false,
    },
    {
      ruleId: 'R-BNSS176',
      title: 'Forensic scene visit and videography',
      severity: 'INFO',
      status: 'NOT_EVALUATED',
      legalRef: ref('BNSS §176(3)', 'BNSS', '176', null),
      message:
        'Depends on the offence’s punishment and a State notification LawVault does not hold.',
      remediation: 'Decide whether it applies.',
      findings: [],
      verifiedByCounsel: false,
    },
    {
      ruleId: 'R-APPROVAL',
      title: 'Pending approvals',
      severity: 'BLOCKER',
      status: 'PASS',
      legalRef: null,
      message: 'Approvals still waiting.',
      remediation: 'Decide them.',
      findings: [],
      verifiedByCounsel: false,
    },
    {
      ruleId: 'R-META-MISSING',
      title: 'Missing capture metadata',
      severity: 'INFO',
      status: 'PASS',
      legalRef: null,
      message: 'Items without capture time or place.',
      remediation: 'Record what is known.',
      findings: [],
      verifiedByCounsel: false,
    },
  ],
};

const field = (
  key: string,
  label: string,
  required: boolean,
  suggested: { text: string | null; ticks: string[] | null; source: string } | null,
  type = 'text',
  options: string[] | null = null,
) => ({ key, label, type, required, options, requiredWhen: null, suggested });

const CERT = {
  evidenceId: EV_ID,
  evidenceCode: EVIDENCE.code,
  part: 'A',
  template: {
    version: 'sec63-schedule-2023.1',
    reference: 'BSA 2023, THE SCHEDULE',
    sourceKey: 'bsa-2023',
    sourceSha256: 'a'.repeat(64),
    heading: ['THE SCHEDULE', 'CERTIFICATE'],
    title: 'PART A',
    filledBy: '(placeholder line for the e2e fixture)',
    lines: [
      'Placeholder line with a {name} blank and a {place} blank.',
      'Placeholder line naming the device: {device}.',
      'Algorithm: {hashAlgorithms}',
      'Value: {hashValue}',
      'Placeholder line for {signDate} and {signPlace}.',
    ],
  },
  fields: [
    field('name', 'Name', true, {
      text: 'Meera Iyer',
      ticks: null,
      source: 'Your LawVault account',
    }),
    field('place', 'Place', true, null),
    field('device', 'Device', false, {
      text: 'Web upload',
      ticks: null,
      source: 'Evidence register',
    }),
    field(
      'hashAlgorithms',
      'Algorithm',
      true,
      { text: null, ticks: ['SHA256'], source: 'LawVault hashes with SHA-256' },
      'multi',
      ['SHA1', 'SHA256', 'MD5', 'Other'],
    ),
    field('hashValue', 'HASH value/s', true, {
      text: SHA,
      ticks: null,
      source: 'Evidence register',
    }),
    field('signDate', 'Date', true, null),
    field('signPlace', 'Place of signing', true, null),
  ],
  context: [
    { label: 'Capture time', value: 'Not recorded', source: 'Missing' },
    { label: 'Registered on ledger', value: 'Block 8', source: 'Ledger' },
  ],
  latest: null,
  history: [],
  canEdit: true,
  notice: 'LawVault never signs. The named person signs the printed certificate.',
};

async function signedIn(page: Page) {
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
    r.fulfill({ json: { accessToken: 'e2e', expiresIn: 900, user: MEERA } }),
  );
  await page.route(`**/api/v1/cases/${CASE_ID}`, (r) => r.fulfill({ json: DETAIL }));
  await page.route(`**/api/v1/cases/${CASE_ID}/compliance`, (r) => r.fulfill({ json: REPORT }));
  await page.route(`**/api/v1/cases/${CASE_ID}/evidence**`, (r) =>
    r.fulfill({ json: { items: [EVIDENCE], nextCursor: null } }),
  );
  await page.route(`**/api/v1/evidence/${EV_ID}`, (r) => r.fulfill({ json: EV_DETAIL }));
  await page.route(`**/api/v1/evidence/${EV_ID}/sec63/A`, (r) => r.fulfill({ json: CERT }));
}

async function openCompliance(page: Page) {
  await page.goto(`${APP}/cases/${CASE_ID}`);
  await page.getByRole('tab', { name: 'Compliance' }).click();
  await expect(page.getByText('Audio-video recording of search and seizure')).toBeVisible();
}

async function openCertificate(page: Page) {
  await page.goto(`${APP}/evidence/${EV_ID}`);
  const panel = page.getByRole('region', { name: 'Section 63 certificate' });
  await expect(panel.getByLabel('Name')).toHaveValue('Meera Iyer');
  await panel.scrollIntoViewIfNeeded();
  return panel;
}

test('compliance tab: flags first, honest about what it cannot decide', async ({ page }) => {
  await page.setViewportSize({ width: 1440, height: 900 });
  await signedIn(page);
  await openCompliance(page);
  await expect(page.getByText('Needs a person to decide')).toBeVisible();
  await expect(page.getByText(/not in the loaded legal corpus/)).toBeVisible();
  await expect(page.getByText(/Search the godown/)).toBeVisible();
});

for (const width of [1024, 1440, 1920]) {
  for (const theme of ['dark', 'light'] as const) {
    test(`P3.4 screens ${width}px ${theme}`, async ({ page }) => {
      await page.addInitScript((t) => {
        localStorage.setItem(
          'lv-ui-prefs',
          JSON.stringify({ state: { theme: t, navCollapsed: false }, version: 0 }),
        );
      }, theme);
      await page.setViewportSize({ width, height: 900 });
      await signedIn(page);
      await openCompliance(page);
      // Nothing may spill sideways at the narrowest desktop width.
      expect(await page.evaluate(() => document.documentElement.scrollWidth)).toBeLessThanOrEqual(
        width,
      );
      await page.evaluate(() => document.fonts.ready);
      await expect(page).toHaveScreenshot(`compliance-${width}-${theme}.png`, { fullPage: true });

      const panel = await openCertificate(page);
      expect(await page.evaluate(() => document.documentElement.scrollWidth)).toBeLessThanOrEqual(
        width,
      );
      await page.evaluate(() => document.fonts.ready);
      await expect(panel).toHaveScreenshot(`sec63-${width}-${theme}.png`);
    });
  }
}

test('axe: compliance tab', async ({ page }) => {
  await page.setViewportSize({ width: 1440, height: 900 });
  await signedIn(page);
  await openCompliance(page);
  const r = await new AxeBuilder({ page }).analyze();
  expect(
    r.violations.map((v) => `${v.id}: ${v.nodes.map((n) => n.target.join(' ')).join(', ')}`),
  ).toEqual([]);
});

test('axe: s.63 certificate panel', async ({ page }) => {
  await page.setViewportSize({ width: 1440, height: 900 });
  await signedIn(page);
  await openCertificate(page);
  const r = await new AxeBuilder({ page })
    .include('[aria-label="Section 63 certificate"]')
    .analyze();
  expect(
    r.violations.map((v) => `${v.id}: ${v.nodes.map((n) => n.target.join(' ')).join(', ')}`),
  ).toEqual([]);
});
