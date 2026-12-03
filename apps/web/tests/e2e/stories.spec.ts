// Screenshot + accessibility check for every design-system story, in both themes.
import AxeBuilder from '@axe-core/playwright';
import { expect, test } from '@playwright/test';
import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';

const SB = 'http://127.0.0.1:6007';

interface IndexEntry {
  id: string;
  type: 'story' | 'docs';
  title: string;
  name: string;
}

// Read the story index produced by `storybook build` (the web server builds it before tests run).
const indexPath = fileURLToPath(new URL('../../storybook-static/index.json', import.meta.url));
let stories: IndexEntry[] = [];
try {
  const index = JSON.parse(readFileSync(indexPath, 'utf8')) as {
    entries: Record<string, IndexEntry>;
  };
  stories = Object.values(index.entries).filter((e) => e.type === 'story');
} catch {
  // First run: the index does not exist until the web server has built Storybook. Re-run the suite.
}

for (const theme of ['dark', 'light'] as const) {
  test.describe(`${theme} theme`, () => {
    for (const s of stories) {
      test(`${s.title} / ${s.name}`, async ({ page }) => {
        await page.goto(`${SB}/iframe.html?id=${s.id}&viewMode=story&globals=theme:${theme}`);
        await page.waitForSelector('#storybook-root > *');
        await page.evaluate(() => document.fonts.ready);
        await page.waitForTimeout(150);
        await expect(page.locator('#storybook-root')).toHaveScreenshot(`${s.id}--${theme}.png`);

        const axe = await new AxeBuilder({ page }).include('#storybook-root').analyze();
        const serious = axe.violations.filter(
          (v) => v.impact === 'serious' || v.impact === 'critical',
        );
        expect(serious.map((v) => `${v.id}: ${v.help} (${v.nodes.length})`)).toEqual([]);
      });
    }
  });
}

test('story index is not empty', () => {
  expect(stories.length).toBeGreaterThan(10);
});
