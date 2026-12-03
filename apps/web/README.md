# @lawvault/web

React 19 + TypeScript (strict) + Vite investigator workspace (spec §19.10).

|               |                                                                                      |
| ------------- | ------------------------------------------------------------------------------------ |
| Routing       | TanStack Router, file-based (`src/routes`), `_app` layout with nav rail + top bar    |
| Server state  | TanStack Query (generated hooks from `packages/api-client-ts` from P1.1)             |
| UI state      | Zustand (`src/app/ui-store.ts`): theme + nav only, never tokens                      |
| Styling       | Tailwind v4 themed **only** from `@lawvault/design-tokens` (default palette removed) |
| Primitives    | Radix, re-skinned in `src/components/ui`                                             |
| Design system | `src/components/ds` — behaviour spec in `docs/design-system.md`                      |

```bash
make web-dev        # http://localhost:5173  (login at /login)
make storybook      # http://localhost:6006
pnpm --filter @lawvault/web test          # Vitest + RTL
pnpm --filter @lawvault/web test:e2e      # Playwright: story screenshots (dark/light) + axe, shell at 1024/1440/1920
pnpm --filter @lawvault/web test:e2e:update   # after an intentional visual change — review the diffs first
```

Rules: no `dangerouslySetInnerHTML` (lint-enforced), no fetching in `useEffect`, no tokens in `localStorage`,
no optimistic updates for custody/approval actions.
