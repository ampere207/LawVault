# @lawvault/design-tokens

"Midnight Ledger" design tokens (spec §19.2) — the single source of the visual language for **both** clients.

```
tokens.json ──scripts/build.ts──┬─ generated/tokens.css   CSS custom properties, @font-face, [data-theme] dark/light
                                ├─ generated/theme.css    Tailwind v4 @theme (default palette removed)
                                ├─ generated/tokens.ts    typed constants (motion, graph styles…)
                                ├─ apps/mobile/lib/core/design_system/tokens/lv_tokens.g.dart
                                └─ apps/mobile/assets/fonts/*.ttf
```

- Fonts (bundled, offline): Fraunces, Inter, JetBrains Mono variable TTFs from google/fonts, SIL OFL 1.1
  (licences in `fonts/`).
- Light-theme values not given in the spec are derived and documented in ADR-004, along with contrast usage rules.
- `pnpm test` checks exact spec values, WCAG AA contrast for every allowed pairing, and that generated files match.

Edit `tokens.json`, then run `make tokens`. Never edit generated files.
