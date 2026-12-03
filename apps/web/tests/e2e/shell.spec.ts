// App shell and login at the desktop widths the spec requires (1024, 1440, 1920).
import AxeBuilder from '@axe-core/playwright';
import { expect, test, type Page } from '@playwright/test';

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

for (const theme of ['dark', 'light'] as const) {
  for (const width of WIDTHS) {
    test(`home shell ${width}px ${theme}`, async ({ page }) => {
      await setTheme(page, theme);
      await page.setViewportSize({ width, height: 900 });
      await page.goto(`${APP}/`);
      await expect(page.getByRole('navigation', { name: 'Primary' })).toBeVisible();
      await expect(page.getByRole('heading', { name: 'No cases yet' })).toBeVisible();
      await page.evaluate(() => document.fonts.ready);
      await expect(page).toHaveScreenshot(`home-${width}-${theme}.png`);
    });

    test(`login ${width}px ${theme}`, async ({ page }) => {
      await setTheme(page, theme);
      await page.setViewportSize({ width, height: 900 });
      await page.goto(`${APP}/login`);
      await expect(page.getByRole('heading', { name: 'Sign in' })).toBeVisible();
      await page.evaluate(() => document.fonts.ready);
      await page.waitForTimeout(200);
      await expect(page).toHaveScreenshot(`login-${width}-${theme}.png`);
    });
  }
}

test('nav rail collapses and keeps accessible names', async ({ page }) => {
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
  await page.goto(`${APP}/`);
  await expect(page.locator('html')).toHaveAttribute('data-theme', 'dark');
  await page.getByRole('button', { name: 'Toggle colour theme' }).click();
  await expect(page.locator('html')).toHaveAttribute('data-theme', 'light');
});

for (const path of ['/', '/login']) {
  test(`no serious axe violations on ${path}`, async ({ page }) => {
    await page.goto(`${APP}${path}`);
    await page.waitForLoadState('networkidle');
    const axe = await new AxeBuilder({ page }).analyze();
    const serious = axe.violations.filter((v) => v.impact === 'serious' || v.impact === 'critical');
    expect(
      serious.map(
        (v) => `${v.id}: ${v.help} → ${v.nodes.map((n) => n.target.join(' ')).join(', ')}`,
      ),
    ).toEqual([]);
  });
}
