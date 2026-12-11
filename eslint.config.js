// Root ESLint flat config for all TypeScript packages in the pnpm workspace.
import js from '@eslint/js';
import tseslint from 'typescript-eslint';
import reactHooks from 'eslint-plugin-react-hooks';
import jsxA11y from 'eslint-plugin-jsx-a11y';
import storybook from 'eslint-plugin-storybook';
import prettier from 'eslint-config-prettier';
import globals from 'globals';

export default tseslint.config(
  {
    ignores: [
      '**/dist/**',
      '**/build/**',
      '**/coverage/**',
      '**/storybook-static/**',
      '**/node_modules/**',
      '**/routeTree.gen.ts',
      'packages/api-client-ts/src/generated/**',
      'packages/api-client-ts/src/generated-zod/**',
      '**/playwright-report/**',
      '**/test-results/**',
      'apps/mobile/**',
      'services/**',
      'blockchain/**',
    ],
  },
  js.configs.recommended,
  ...tseslint.configs.strict,
  {
    languageOptions: { globals: { ...globals.node } },
    rules: {
      '@typescript-eslint/consistent-type-imports': 'error',
      '@typescript-eslint/no-unused-vars': ['error', { argsIgnorePattern: '^_' }],
      // NestJS modules are decorated empty classes.
      '@typescript-eslint/no-extraneous-class': ['error', { allowWithDecorator: true }],
    },
  },
  {
    // Caliper loads workload modules with require(), so they stay CommonJS.
    files: ['eval/harness/caliper/workload/**/*.js'],
    languageOptions: { sourceType: 'commonjs' },
    rules: { '@typescript-eslint/no-require-imports': 'off' },
  },
  {
    files: ['apps/api/**/*.ts'],
    languageOptions: {
      parserOptions: { emitDecoratorMetadata: true, experimentalDecorators: true },
    },
  },
  {
    files: ['apps/web/**/*.{ts,tsx}', 'apps/verify-portal/**/*.ts'],
    languageOptions: { globals: { ...globals.browser } },
    plugins: { 'react-hooks': reactHooks },
    rules: {
      ...reactHooks.configs.recommended.rules,
      // Spec §19.10 / CLAUDE.md: evidence text is untrusted and must render as plain text.
      'no-restricted-syntax': [
        'error',
        {
          selector: "JSXAttribute[name.name='dangerouslySetInnerHTML']",
          message: 'dangerouslySetInnerHTML is forbidden (spec §19.10). Render text as text.',
        },
        {
          selector:
            "MemberExpression[object.name='localStorage'][property.name=/^(setItem|getItem)$/]",
          message:
            'Do not use localStorage directly; tokens must never be stored there. Use the ui store.',
        },
      ],
    },
  },
  {
    files: ['apps/web/**/*.tsx'],
    ...jsxA11y.flatConfigs.recommended,
  },
  {
    files: ['apps/web/**/*.tsx'],
    rules: {
      'jsx-a11y/label-has-associated-control': [
        'error',
        { labelComponents: ['Label'], assert: 'htmlFor' },
      ],
    },
  },
  {
    // e2e tests seed UI preferences (never tokens) into storage to set up a theme.
    files: ['apps/web/tests/**/*.ts'],
    rules: { 'no-restricted-syntax': 'off' },
  },
  ...storybook.configs['flat/recommended'],
  prettier,
);
