import type { StorybookConfig } from '@storybook/react-vite';

const config: StorybookConfig = {
  stories: ['../src/**/*.stories.@(ts|tsx)'],
  addons: ['@storybook/addon-a11y'],
  framework: { name: '@storybook/react-vite', options: {} },
  core: { disableTelemetry: true },
  // The router plugin is only needed by the app, not by isolated component stories.
  viteFinal: async (cfg) => ({
    ...cfg,
    plugins: (cfg.plugins ?? []).filter(
      (p) => !(p && typeof p === 'object' && 'name' in p && String(p.name).includes('tanstack')),
    ),
  }),
};
export default config;
