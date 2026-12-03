import { defineConfig, devices } from '@playwright/test';

// Story screenshots (dark + light) + axe, and the app shell at the spec's desktop widths (CLAUDE.md §6).
export default defineConfig({
  testDir: './tests/e2e',
  fullyParallel: true,
  forbidOnly: !!process.env.CI,
  retries: process.env.CI ? 1 : 0,
  reporter: process.env.CI
    ? [['github'], ['html', { open: 'never' }]]
    : [['list'], ['html', { open: 'never' }]],
  snapshotPathTemplate: '{testDir}/__screenshots__/{testFilePath}/{arg}{ext}',
  expect: {
    toHaveScreenshot: { maxDiffPixelRatio: 0.01, animations: 'disabled', caret: 'hide' },
  },
  use: { ...devices['Desktop Chrome'], colorScheme: 'dark', reducedMotion: 'reduce' },
  webServer: [
    {
      command:
        'pnpm build-storybook && python3 -m http.server 6007 --bind 127.0.0.1 -d storybook-static',
      url: 'http://127.0.0.1:6007/index.json',
      reuseExistingServer: !process.env.CI,
      timeout: 240_000,
    },
    {
      command: 'pnpm build && pnpm preview',
      url: 'http://127.0.0.1:4173',
      reuseExistingServer: !process.env.CI,
      timeout: 240_000,
    },
  ],
});
