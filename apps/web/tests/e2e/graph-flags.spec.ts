// Behaviour of the case Graph and Screening flags tabs (open work plan step 8). reviews.spec.ts screenshots both
// tabs with the canvas masked; this spec drives them: graph layout, filters and the node/link panel on the real
// Cytoscape canvas, and the flags' states, truth levels and review flow (no optimistic update). Axe on each state.
// The API is mocked at the network layer; every value is synthetic.
import AxeBuilder from '@axe-core/playwright';
import { expect, test, type Page } from '@playwright/test';

const APP = 'http://127.0.0.1:4173';
const CASE_ID = '0193a1b2-0000-7000-8000-00000000c001';
const EV = (n: number) => `0193a1b2-0000-7000-8000-00000000e00${n}`;
const MEERA = {
  id: '0193a1b2-0000-7000-8000-000000000002',
  username: 'meera.investigator',
  name: 'Meera Iyer',
  org: 'POLICE',
  roles: ['INVESTIGATOR'],
};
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
  lead: { id: MEERA.id, name: MEERA.name, username: MEERA.username, org: 'POLICE' },
  myRole: 'LEAD',
  evidenceCount: 4,
  createdAt: '2026-12-01T04:30:00Z',
  updatedAt: '2026-12-03T06:00:00Z',
  description: null,
  can: {
    manageMembers: true,
    upload: true,
    edit: true,
    viewCompliance: true,
    generateDossier: true,
  },
};

const node = (id: string, type: string, label: string, props: Record<string, unknown> = {}) => ({
  id,
  type,
  label,
  props,
});
const edge = (
  id: string,
  type: string,
  source: string,
  target: string,
  provenance: string,
  props: Record<string, unknown> = {},
) => ({ id, type, source, target, provenance, props: { source: 'fixture', ...props } });
const GRAPH = {
  caseId: CASE_ID,
  nodes: [
    node(EV(1), 'EVIDENCE', 'LV-EV-2026-000001', { kind: 'ORIGINAL' }),
    node(EV(2), 'EVIDENCE', 'LV-EV-2026-000002', { kind: 'ORIGINAL' }),
    node(EV(3), 'EVIDENCE', 'LV-EV-2026-000003', { kind: 'ORIGINAL' }),
    node(EV(4), 'EVIDENCE', 'LV-EV-2026-000004', { kind: 'ORIGINAL' }),
    node('device:dev-1', 'DEVICE', 'Phone · Pixel 7'),
    node('loc:tdr1v9q', 'LOCATION', 'tdr1v9q'),
    node('entity:plate', 'ENTITY', 'KA-01-AB-1234'),
  ],
  edges: [
    edge('e1', 'CAPTURED_BY', EV(1), 'device:dev-1', 'OBSERVED'),
    edge('e2', 'CAPTURED_BY', EV(2), 'device:dev-1', 'OBSERVED'),
    edge('e3', 'AT', EV(1), 'loc:tdr1v9q', 'OBSERVED', { accuracyM: 12 }),
    edge('e4', 'MENTIONS', EV(3), 'entity:plate', 'ALGORITHMIC', { confidence: 0.81 }),
    edge('e5', 'TEMPORAL_NEAR', EV(1), EV(2), 'OBSERVED', { deltaSec: 480 }),
    edge('e6', 'CORRELATED', EV(2), EV(3), 'HUMAN_CONFIRMED', {
      class: 'RELATED',
      status: 'CONFIRMED',
      reviewedBy: 'Meera Iyer',
      reasons: ['same plate in OCR text'],
    }),
    edge('e7', 'CORRELATED', EV(3), EV(4), 'ALGORITHMIC', {
      class: 'DUPLICATE',
      status: 'REJECTED',
      confidence: 0.55,
      reasons: ['similar size'],
    }),
  ],
  chains: [],
};

const anomaly = (n: number, kind: string, status: string, summary: string, extra = {}) => ({
  id: `0193a1b2-0000-7000-8000-0000000000f${n}`,
  caseId: CASE_ID,
  evidence: { id: EV(n), code: `LV-EV-2026-00000${n}`, title: `Item ${n}`, mediaType: 'IMAGE' },
  kind,
  rule: kind === 'ELA_SUSPECT' ? 'ela.v1' : 'metadata.v1',
  score: 0.62,
  summary,
  details: { exifTime: '2026-12-03T11:40:00Z', uploadTime: '2026-12-03T08:40:00Z' },
  limitations: 'Screening signal only; recompression and editing apps can trigger it.',
  engine: 'lawvault-screening',
  modelVersion: '1.0.0',
  jobId: null,
  status,
  reviewNote: null,
  reviewedBy: null,
  reviewedAt: null,
  createdAt: '2026-12-03T10:00:00Z',
  ...extra,
});
const OPEN = anomaly(1, 'ELA_SUSPECT', 'OPEN', 'Error-level pattern differs in one region.');
const ESCALATED = anomaly(
  2,
  'METADATA_INCONSISTENT',
  'ESCALATED',
  'EXIF time is 3 h after upload.',
  {
    reviewNote: 'needs FSL look',
    reviewedBy: 'Kavya Rao',
    reviewedAt: '2026-12-03T12:00:00Z',
  },
);
const DISMISSED = anomaly(3, 'FORMAT_CHANGE', 'DISMISSED', 'Re-saved as PNG.', {
  reviewNote: 'exported by the messaging app',
  reviewedBy: 'Meera Iyer',
  reviewedAt: '2026-12-03T13:00:00Z',
});
const CONFIRMED = anomaly(4, 'LOCATION_TIME_CONFLICT', 'CONFIRMED', 'GPS 40 km from the scene.', {
  reviewNote: 'phone was elsewhere',
  reviewedBy: 'Meera Iyer',
  reviewedAt: '2026-12-03T14:00:00Z',
});

async function signedIn(page: Page) {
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
  await page.route(`**/api/v1/cases/${CASE_ID}/evidence**`, (r) =>
    r.fulfill({ json: { items: [], nextCursor: null } }),
  );
}

async function openTab(page: Page, tab: string) {
  await page.setViewportSize({ width: 1440, height: 900 });
  await page.goto(`${APP}/cases/${CASE_ID}`);
  await page.getByRole('tab', { name: tab }).click();
}

type Placed = { id: string; x: number; y: number; w: number; h: number };
type Drawn = {
  box: { x: number; y: number; w: number; h: number };
  nodes: Placed[];
  edges: { id: string; x: number; y: number; style: string }[];
};
/** The parts of a Cytoscape element this spec reads (the instance is kept on its container). */
type CyEl = {
  id: () => string;
  renderedPosition: () => { x: number; y: number };
  renderedMidpoint: () => { x: number; y: number };
  renderedWidth: () => number;
  renderedHeight: () => number;
  style: (name: string) => string;
  numericStyle: (name: string) => number;
};
type Cy = { nodes: () => CyEl[]; edges: () => CyEl[] };

/** Rendered node and edge-midpoint positions, in page coordinates. */
async function layout(page: Page): Promise<Drawn | null> {
  return page.getByRole('img', { name: /Evidence graph/ }).evaluate((el): Drawn | null => {
    const cy = (el as unknown as { _cyreg?: { cy?: Cy } })._cyreg?.cy;
    if (!cy) return null;
    const box = el.getBoundingClientRect();
    const nodes = cy.nodes().map((n) => {
      const p = n.renderedPosition();
      const w = n.renderedWidth();
      return { id: n.id(), x: box.x + p.x, y: box.y + p.y, w, h: n.renderedHeight() };
    });
    const edges = cy.edges().map((e) => {
      const p = e.renderedMidpoint();
      return {
        id: e.id(),
        x: box.x + p.x,
        y: box.y + p.y,
        style: e.numericStyle('line-outline-width') > 0 ? 'double' : e.style('line-style'),
      };
    });
    return { box: { x: box.x, y: box.y, w: box.width, h: box.height }, nodes, edges };
  });
}

async function drawn(page: Page): Promise<Drawn> {
  const l = await layout(page);
  if (!l) throw new Error('graph not drawn');
  return l;
}

function at<T extends { id: string }>(items: T[], id: string): T {
  const found = items.find((x) => x.id === id);
  if (!found) throw new Error(`${id} not drawn`);
  return found;
}

test.describe('graph canvas', () => {
  test('lays out every node inside the canvas without overlaps, edges styled by truth level', async ({
    page,
  }) => {
    await signedIn(page);
    await page.route(`**/api/v1/cases/${CASE_ID}/graph`, (r) => r.fulfill({ json: GRAPH }));
    await openTab(page, 'Graph');
    await expect.poll(async () => (await layout(page))?.nodes.length).toBe(7);
    const l = await drawn(page);
    for (const n of l.nodes) {
      expect(n.x, n.id).toBeGreaterThanOrEqual(l.box.x);
      expect(n.x, n.id).toBeLessThanOrEqual(l.box.x + l.box.w);
      expect(n.y, n.id).toBeGreaterThanOrEqual(l.box.y);
      expect(n.y, n.id).toBeLessThanOrEqual(l.box.y + l.box.h);
    }
    for (const [i, a] of l.nodes.entries())
      for (const b of l.nodes.slice(i + 1)) {
        expect(Math.hypot(a.x - b.x, a.y - b.y), `${a.id} vs ${b.id}`).toBeGreaterThan(
          Math.max(a.w, b.w) / 2,
        );
      }
    // Rejected links are hidden by default; observed solid, suggested dashed, confirmed double.
    const style = Object.fromEntries(l.edges.map((e) => [e.id, e.style]));
    expect(style).toEqual({
      e1: 'solid',
      e2: 'solid',
      e3: 'solid',
      e4: 'dashed',
      e5: 'solid',
      e6: 'double',
    });
  });

  test('filters hide context nodes and show rejected links on request', async ({ page }) => {
    await signedIn(page);
    await page.route(`**/api/v1/cases/${CASE_ID}/graph`, (r) => r.fulfill({ json: GRAPH }));
    await openTab(page, 'Graph');
    await expect.poll(async () => (await layout(page))?.nodes.length).toBe(7);
    await page.getByLabel('People, devices, places and entities').uncheck();
    await expect
      .poll(async () => (await layout(page))?.nodes.map((n) => n.id).sort())
      .toEqual([EV(1), EV(2), EV(3), EV(4)]);
    // Only links between the remaining items stay.
    expect((await drawn(page)).edges.map((e) => e.id).sort()).toEqual(['e5', 'e6']);
    await page.getByLabel('Rejected links').check();
    await expect
      .poll(async () => (await layout(page))?.edges.map((e) => e.id).sort())
      .toEqual(['e5', 'e6', 'e7']);
  });

  test('selecting a node or a link explains it, with its truth level and source', async ({
    page,
  }) => {
    await signedIn(page);
    await page.route(`**/api/v1/cases/${CASE_ID}/graph`, (r) => r.fulfill({ json: GRAPH }));
    await openTab(page, 'Graph');
    await expect(
      page.getByText('Select a node or a link to see where it comes from.'),
    ).toBeVisible();
    await expect.poll(async () => (await layout(page))?.nodes.length).toBe(7);
    let l = await drawn(page);
    const ev2 = at(l.nodes, EV(2));
    await page.mouse.click(ev2.x, ev2.y);
    const panel = page
      .getByRole('complementary')
      .filter({ hasText: 'Evidence: LV-EV-2026-000002' });
    await expect(panel).toBeVisible();
    await expect(panel.getByRole('link', { name: 'Open evidence' })).toHaveAttribute(
      'href',
      `/evidence/${EV(2)}`,
    );

    l = await drawn(page);
    const confirmed = at(l.edges, 'e6');
    await page.mouse.click(confirmed.x, confirmed.y);
    const link = page
      .getByRole('complementary')
      .filter({ hasText: 'LV-EV-2026-000002 — correlated — LV-EV-2026-000003' });
    await expect(link).toBeVisible();
    await expect(link.locator('[data-truth="confirmed"]')).toHaveText(
      /Confirmed by an investigator/,
    );
    await expect(link.getByText('same plate in OCR text')).toBeVisible();

    const mention = at(l.edges, 'e4');
    await page.mouse.click(mention.x, mention.y);
    const sug = page.getByRole('complementary').filter({ hasText: '— mentions —' });
    await expect(sug.locator('[data-truth="suggested"]')).toHaveText(/Suggested — computed/);

    const r = await new AxeBuilder({ page }).analyze();
    expect(r.violations.map((v) => v.id)).toEqual([]);
  });

  test('the canvas is redrawn in the new colours when the theme changes', async ({ page }) => {
    await signedIn(page);
    await page.route(`**/api/v1/cases/${CASE_ID}/graph`, (r) => r.fulfill({ json: GRAPH }));
    await openTab(page, 'Graph');
    await expect.poll(async () => (await layout(page))?.nodes.length).toBe(7);
    // Label colour on the canvas vs the theme's primary text token, both as computed rgb().
    const colours = () =>
      page.getByRole('img', { name: /Evidence graph/ }).evaluate((el) => {
        const probe = document.createElement('span');
        probe.style.color = 'var(--lv-color-text-primary)';
        document.body.append(probe);
        const token = getComputedStyle(probe).color.replace(/\s/g, '');
        probe.remove();
        const cy = (el as unknown as { _cyreg?: { cy?: Cy } })._cyreg?.cy;
        const label = cy?.nodes()[0]?.style('color').replace(/\s/g, '') ?? '';
        return { token, label };
      });
    const dark = await colours();
    expect(dark.label).toBe(dark.token);
    await page.getByRole('button', { name: 'Toggle colour theme' }).click();
    await expect.poll(async () => (await colours()).token).not.toBe(dark.token);
    await expect
      .poll(async () => {
        const c = await colours();
        return c.label === c.token;
      })
      .toBe(true);
  });

  test('empty and error states', async ({ page }) => {
    await signedIn(page);
    let fail = false;
    await page.route(`**/api/v1/cases/${CASE_ID}/graph`, (r) =>
      fail
        ? r.fulfill({
            status: 503,
            contentType: 'application/problem+json',
            json: {
              type: 'about:blank',
              title: 'Graph unavailable',
              status: 503,
              code: 'GRAPH_UNAVAILABLE',
            },
          })
        : r.fulfill({ json: { caseId: CASE_ID, nodes: [], edges: [], chains: [] } }),
    );
    await openTab(page, 'Graph');
    await expect(page.getByText('No graph yet')).toBeVisible();
    fail = true;
    await page.reload();
    await page.getByRole('tab', { name: 'Graph' }).click();
    await expect(page.getByRole('button', { name: /Try again|Retry/ })).toBeVisible();
  });
});

test.describe('screening flags', () => {
  test('each state keeps its own truth level and wording; nothing says "altered"', async ({
    page,
  }) => {
    await signedIn(page);
    await page.route(`**/api/v1/cases/${CASE_ID}/anomalies**`, (r) => {
      const status = new URL(r.request().url()).searchParams.get('status');
      const items =
        status === 'open'
          ? [OPEN, ESCALATED]
          : status === 'reviewed'
            ? [DISMISSED, CONFIRMED]
            : [OPEN, ESCALATED, DISMISSED, CONFIRMED];
      return r.fulfill({ json: { items, counts: { open: 2, reviewed: 2 } } });
    });
    await openTab(page, 'Screening flags');
    await expect(page.getByRole('tab', { name: 'Open (2)' })).toHaveAttribute(
      'aria-selected',
      'true',
    );
    const card = (s: string) => page.getByRole('article').filter({ hasText: s });
    await expect(card('Error-level pattern').locator('[data-truth="suggested"]')).toHaveText(
      'Flagged for review',
    );
    await expect(card('EXIF time').locator('[data-truth="suggested"]')).toHaveText(
      'Escalated to an expert',
    );
    await expect(
      card('EXIF time').getByText(/Escalated by Kavya Rao.*needs FSL look/),
    ).toBeVisible();
    await expect(
      card('Error-level pattern').getByText(
        /Flagged for review by lawvault-screening \(ela\.v1, 1\.0\.0\)/,
      ),
    ).toBeVisible();
    // Escalated flags can no longer be escalated again.
    await expect(
      card('EXIF time').getByRole('button', { name: 'Escalate to an expert' }),
    ).toHaveCount(0);

    await page.getByRole('tab', { name: 'Reviewed (2)' }).click();
    await expect(card('Re-saved as PNG').locator('[data-truth="rejected"]')).toHaveText(
      'Dismissed',
    );
    await expect(card('GPS 40 km').locator('[data-truth="confirmed"]')).toHaveText(
      'Inconsistency confirmed',
    );
    await expect(card('GPS 40 km').getByRole('button')).toHaveCount(0);
    await page.getByRole('tab', { name: 'All' }).click();
    await expect(page.getByRole('article')).toHaveCount(4);
    // The flags never overclaim (CLAUDE.md §2: "suggested" or "flagged for review", never proven or fake).
    await expect(
      page.getByRole('article').filter({ hasText: /\b(altered|tampered|fake|forged|proven)\b/i }),
    ).toHaveCount(0);
    await expect(page.getByText(/not a finding that anything was altered/)).toBeVisible();

    const r = await new AxeBuilder({ page }).analyze();
    expect(r.violations.map((v) => v.id)).toEqual([]);
  });

  test('a decision needs a note and shows only after the server records it', async ({ page }) => {
    await signedIn(page);
    let reviewed = false;
    let release: () => void = () => {};
    const held = new Promise<void>((res) => (release = res));
    const posts: unknown[] = [];
    await page.route(`**/api/v1/cases/${CASE_ID}/anomalies**`, (r) =>
      r.fulfill({
        json: reviewed
          ? { items: [], counts: { open: 0, reviewed: 1 } }
          : { items: [OPEN], counts: { open: 1, reviewed: 0 } },
      }),
    );
    await page.route(`**/api/v1/anomalies/${OPEN.id}/review`, async (r) => {
      posts.push(r.request().postDataJSON());
      await held;
      reviewed = true;
      await r.fulfill({
        json: { ...OPEN, status: 'DISMISSED', reviewNote: 'ok', reviewedBy: 'Meera Iyer' },
      });
    });
    await openTab(page, 'Screening flags');
    const card = page.getByRole('article').filter({ hasText: 'Error-level pattern' });
    await card.getByRole('button', { name: 'Dismiss — explained' }).click();
    await expect(card.getByRole('alert')).toHaveText('Add a short note explaining the decision.');
    expect(posts).toEqual([]);

    await card.getByLabel('Note (required)').fill('recompressed by WhatsApp; original checked');
    await card.getByRole('button', { name: 'Dismiss — explained' }).click();
    // While the server has not answered, the card still shows the flag as open (no optimistic update).
    await expect(card.getByRole('status')).toHaveText('Saving…');
    await expect(card.locator('[data-truth="suggested"]')).toHaveText('Flagged for review');
    release();
    await expect(page.getByText('Nothing flagged')).toBeVisible();
    expect(posts).toEqual([
      { decision: 'DISMISS', note: 'recompressed by WhatsApp; original checked' },
    ]);
  });
});
