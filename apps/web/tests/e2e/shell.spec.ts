// App shell, login and admin at the desktop widths the spec requires (1024, 1440, 1920).
// The API is mocked at the network layer (page.route): these are UI checks, not API tests.
import AxeBuilder from '@axe-core/playwright';
import { expect, test, type Page } from '@playwright/test';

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
const WIDTHS = [1024, 1440, 1920] as const;

async function setTheme(page: Page, theme: 'dark' | 'light') {
  await page.addInitScript((t) => {
    localStorage.setItem(
      'lv-ui-prefs',
      JSON.stringify({ state: { theme: t, navCollapsed: false }, version: 0 }),
    );
  }, theme);
}

const ADMIN = {
  id: '0193a1b2-0000-7000-8000-000000000001',
  username: 'asha.admin',
  name: 'Asha Rao',
  org: 'POLICE',
  roles: ['SYSTEM_ADMIN'],
};

const USERS = [
  {
    ...ADMIN,
    email: 'asha@police.example',
    status: 'ACTIVE',
    mfaEnrolled: true,
    lastLoginAt: '2026-12-03T04:30:00Z',
  },
  {
    id: '0193a1b2-0000-7000-8000-000000000002',
    username: 'meera.investigator',
    name: 'Meera Iyer',
    email: 'meera@police.example',
    org: 'POLICE',
    roles: ['INVESTIGATOR'],
    status: 'ACTIVE',
    mfaEnrolled: true,
    lastLoginAt: '2026-12-01T09:30:00Z',
  },
  {
    id: '0193a1b2-0000-7000-8000-000000000003',
    username: 'kiran.fsl',
    name: 'Kiran Das',
    email: 'kiran@fsl.example',
    org: 'FSL',
    roles: ['FORENSIC_ANALYST'],
    status: 'SUSPENDED',
    mfaEnrolled: false,
    lastLoginAt: null,
  },
];

/** A valid refresh cookie, as the API would answer it. */
/** Anything a test does not mock answers 404, so no request reaches a live API (registered first: later routes win). */
async function isolated(page: Page) {
  await page.route('**/api/v1/**', (r) =>
    r.fulfill({
      status: 404,
      contentType: 'application/problem+json',
      json: { type: 'about:blank', title: 'Not found', status: 404, code: 'NOT_FOUND' },
    }),
  );
}

async function signedIn(page: Page, roles = ADMIN.roles) {
  await isolated(page);
  await page.route('**/api/v1/auth/refresh', (r) =>
    r.fulfill({ json: { accessToken: 'e2e', expiresIn: 900, user: { ...ADMIN, roles } } }),
  );
  await page.route('**/api/v1/admin/users', (r) => r.fulfill({ json: { items: USERS } }));
}

/** No session: the refresh is rejected. */
async function signedOut(page: Page) {
  await isolated(page);
  await page.route('**/api/v1/auth/refresh', (r) =>
    r.fulfill({
      status: 401,
      contentType: 'application/problem+json',
      json: { type: 'about:blank', title: 'Unauthorized', status: 401, code: 'REFRESH_INVALID' },
    }),
  );
}

for (const theme of ['dark', 'light'] as const) {
  for (const width of WIDTHS) {
    test(`home shell ${width}px ${theme}`, async ({ page }) => {
      await setTheme(page, theme);
      await signedIn(page);
      await page.setViewportSize({ width, height: 900 });
      await page.goto(`${APP}/`);
      await expect(page.getByRole('navigation', { name: 'Primary' })).toBeVisible();
      await expect(page.getByRole('heading', { name: 'No cases yet' })).toBeVisible();
      await page.evaluate(() => document.fonts.ready);
      await expect(page).toHaveScreenshot(`home-${width}-${theme}.png`);
    });

    test(`login ${width}px ${theme}`, async ({ page }) => {
      await setTheme(page, theme);
      await signedOut(page);
      await page.setViewportSize({ width, height: 900 });
      await page.goto(`${APP}/login`);
      await expect(page.getByRole('heading', { name: 'Sign in' })).toBeVisible();
      await page.evaluate(() => document.fonts.ready);
      await page.waitForTimeout(200);
      await expect(page).toHaveScreenshot(`login-${width}-${theme}.png`);
    });
  }

  test(`admin users 1440px ${theme}`, async ({ page }) => {
    await setTheme(page, theme);
    await signedIn(page);
    await page.setViewportSize({ width: 1440, height: 900 });
    await page.goto(`${APP}/admin`);
    await expect(page.getByRole('row', { name: /Meera Iyer/ })).toBeVisible();
    await page.evaluate(() => document.fonts.ready);
    await expect(page).toHaveScreenshot(`admin-1440-${theme}.png`);
  });
}

test('without a session, workspace routes redirect to sign-in and come back after', async ({
  page,
}) => {
  await signedOut(page);
  await page.goto(`${APP}/cases`);
  await expect(page.getByRole('heading', { name: 'Sign in' })).toBeVisible();
  expect(new URL(page.url()).searchParams.get('redirect')).toBe('/cases');

  await page.route('**/api/v1/auth/login', (r) =>
    r.fulfill({ json: { stage: 'MFA_VERIFY', mfaToken: 'm' } }),
  );
  await page.route('**/api/v1/auth/mfa/verify', (r) =>
    r.fulfill({ json: { accessToken: 'e2e', expiresIn: 900, user: ADMIN } }),
  );
  await page.getByLabel('Username').fill('asha.admin');
  await page.getByLabel('Password').fill('not-a-real-password');
  await page.getByRole('button', { name: 'Continue' }).click();
  await page.getByLabel('Authenticator code').fill('123456');
  await page.getByRole('button', { name: 'Sign in' }).click();
  await expect(page.getByRole('heading', { name: 'Cases', level: 1 })).toBeVisible();
});

test('admin nav and page are hidden from non-admins', async ({ page }) => {
  await signedIn(page, ['INVESTIGATOR']);
  await page.goto(`${APP}/admin`);
  await expect(page.getByRole('heading', { name: 'Admins only' })).toBeVisible();
  await expect(page.getByRole('link', { name: 'Admin' })).toHaveCount(0);
});

test('nav rail collapses and keeps accessible names', async ({ page }) => {
  await signedIn(page);
  await page.goto(`${APP}/`);
  await page.getByRole('button', { name: 'Collapse navigation' }).click();
  await expect(page.getByRole('navigation', { name: 'Primary' })).toHaveAttribute(
    'data-collapsed',
    'true',
  );
  await expect(page.getByRole('link', { name: 'Cases' })).toBeVisible();
  await page.getByRole('link', { name: 'Cases' }).click();
  await expect(page.getByRole('heading', { name: 'Cases', level: 1 })).toBeVisible();
});

test('theme toggle switches data-theme', async ({ page }) => {
  await signedIn(page);
  await page.goto(`${APP}/`);
  await expect(page.locator('html')).toHaveAttribute('data-theme', 'dark');
  await page.getByRole('button', { name: 'Toggle colour theme' }).click();
  await expect(page.locator('html')).toHaveAttribute('data-theme', 'light');
});

for (const path of ['/', '/login', '/admin']) {
  test(`no serious axe violations on ${path}`, async ({ page }) => {
    if (path === '/login') await signedOut(page);
    else await signedIn(page);
    await page.goto(`${APP}${path}`);
    // Wait for the rendered page, not network idle: the workspace polls (ledger status, alerts).
    await expect(page.getByRole('heading').first()).toBeVisible();
    const axe = await new AxeBuilder({ page }).analyze();
    const serious = axe.violations.filter((v) => v.impact === 'serious' || v.impact === 'critical');
    expect(
      serious.map(
        (v) => `${v.id}: ${v.help} → ${v.nodes.map((n) => n.target.join(' ')).join(', ')}`,
      ),
    ).toEqual([]);
  });
}
