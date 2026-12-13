# ADR-004: Derived light-theme tokens and contrast usage rules

- **Status:** Accepted
- **Date:** 2026-12-03
- **Milestone:** P1.0
- **Spec sections affected:** §19.2

## Context

Spec §19.2 gives the full dark palette but only 7 light ("Paper Record") values: `bg.base #F6F3EC`,
`bg.raised #FFFFFF`, `text.primary #11151D`, `brand.brass #8F6412`, `state.verified #138A52`,
`state.mismatch #C62828`, `truth.suggested #5B49D6`. Both clients need a complete light scheme with the same keys.

The spec also says all pairs meet WCAG 2.2 AA (4.5:1 body, 3:1 large/UI). Measured on 2026-12-03:

- dark `text.tertiary #6C7788` on `bg.base` = **4.37:1** (passes 3:1, not 4.5:1);
- light `state.verified #138A52` on `bg.base` = **3.96:1** (passes 3:1, not 4.5:1).

## Decision

1. **Spec values are used verbatim**; a token test asserts them.
2. Missing light values are **derived** (warm paper neutrals, darkened state/org hues) and listed below.
3. **Usage rules** (enforced by `packages/design-tokens/test/contrast.test.ts`):
   - Body text uses only `text.primary` / `text.secondary` (≥ 4.5:1 on every surface, both themes).
   - `text.tertiary`, `brand.*`, `state.*`, `truth.*`, `org.*` are **UI / large-text colours** (≥ 3:1): icons,
     borders, rings, glyph cells, ≥ 18.66 px bold or ≥ 24 px text. State and org chips put the colour on an icon,
     dot or border and keep the label in `text.primary`, so colour is never the only signal (§19.8).
   - Text on brass buttons uses `on.brass` (≥ 4.5:1).

| Token                             | Light (derived unless spec)                                     |
| --------------------------------- | --------------------------------------------------------------- |
| bg.overlay / bg.sunken            | `#FFFDF8` / `#ECE7DC`                                           |
| line.subtle / line.strong         | `#E2DCCF` / `#B9AF9C`                                           |
| text.secondary / text.tertiary    | `#3E4756` / `#5B6474`                                           |
| brand.brassSoft                   | `#B98A35`                                                       |
| state.pending / state.unavailable | `#9A5B00` / `#5E6878`                                           |
| truth.observed / truth.confirmed  | = text.primary `#11151D` / = brass `#8F6412`                    |
| org.police / org.fsl / org.court  | `#2F5BC8` / `#0B7A70` / `#8A3CC2`                               |
| on.brass (both themes)            | dark `#070A10`, light `#FFFFFF`                                 |
| elevation.highlight / shadow      | dark `#FFFFFF0F` / `#00000066`; light `#FFFFFFB3` / `#1A140A1A` |

Type weights and letter-spacing are not in the spec either; chosen values: display/title 600, heading 600, body
400, caption 500, mono 450.

## Consequences

- Light theme is complete and tested; designers can adjust derived values without touching spec ones.
- The high-contrast outdoor mode (§19.2) is not part of P1.0; it will add a third palette (P4.4 polish or earlier
  with the field capture screens).

## Alternatives considered

- Lightening dark `text.tertiary` to reach 4.5:1 — would change a spec value; rejected in favour of usage rules.

## Addendum 2026-12-13: text-safe state colours (`ink.*`)

The spec's state colours (§19.2) are kept verbatim and still meet 3:1 for icons, chip borders and glyphs. In the
light theme two of them are below 4.5:1 when used as text: `state.verified` `#138A52` (3.56:1 on `bg.sunken`)
and `state.pending` `#9A5B00` (4.40:1). About 43 web text usages and 3 mobile ones used them that way.

Decision: a derived group `ink` holds the state colours for text. Light: verified `#0F7545` (≥ 4.66:1 on every
surface), pending `#925500` (≥ 4.84:1); mismatch and unavailable keep the spec values, which already pass. Dark
`ink` equals dark `state` (all ≥ 5.7:1). Text uses `text-ink-*` (web) / `lv.ink*` (mobile); icons, borders and
fills keep `state.*`. `packages/design-tokens/test/contrast.test.ts` checks every `ink` colour as body text.
