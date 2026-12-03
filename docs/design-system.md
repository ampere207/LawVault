# Midnight Ledger — signature component behaviour (shared spec)

One behavioural spec, two implementations: React (`apps/web/src/components/ds`) and Flutter
(`apps/mobile/lib/core/design_system/components`). Visual parity is checked by Playwright story screenshots and
Flutter goldens. Colours, type, radii and motion come **only** from `packages/design-tokens` (spec §19.2, ADR-004).

## Shared rules

- Colour is never the only signal: every state has an icon and a text label (§19.8).
- State and org colours are UI colours (≥ 3:1): use them for icons, borders, dots and glyph cells; labels stay in
  `text.primary` / `text.secondary`.
- Missing data is shown with the **hatched** treatment and the word "missing", never left blank (§4.11, §19.4).
- Motion uses `motion.duration.*` and `motion.easing.*`; with reduced motion, state changes cross-fade only and nothing
  rotates.
- Times display in `Asia/Kolkata` by default as `02 Dec 2026, 14:03:22 IST`; compact form `14:03:22`.

## HashGlyph

Deterministic visual fingerprint of a SHA-256 (64 lowercase hex chars).

- Grid 8 columns × 4 rows = 32 cells. Cell `i` uses byte `b = hex[2i..2i+2]`.
- Tone = `b >> 6` → `0 brand.brass`, `1 org.fsl`, `2 org.police`, `3 org.court` (state colours are deliberately
  not used, so a glyph never looks like a trust state).
- Intensity = `0.28 + 0.72 × (b & 0x3F) / 63`, applied as fill opacity.
- Short hex: first 4 + `…` + last 4 (`9f3a…c21e`) in JetBrains Mono.
- Tap/click copies the full hash and announces "Hash copied".
- **Compare mode** (`compareWith`): differing cells keep full opacity with a `state.mismatch` outline; equal cells
  drop to 25 % opacity; caption "N of 32 cells differ". Used on mismatch screens.
- Invalid input renders the hatched "hash missing" placeholder.

## IntegritySeal

Circular seal. States and labels (accessible name = "Integrity: <label>"):

| State       | Visual                                                             | Label                                  |
| ----------- | ------------------------------------------------------------------ | -------------------------------------- |
| VERIFIED    | brass rim, ticked inner ring, green core, embossed check           | Verified — matches the registered hash |
| PENDING     | dashed `state.pending` rim, rotating (static under reduced motion) | Verification pending                   |
| MISMATCH    | `state.mismatch` rim and core, crack through the seal, `!`         | Hash mismatch — escalated              |
| UNAVAILABLE | dotted grey rim, cloud-off mark                                    | Storage unavailable — not checked      |
| UNVERIFIED  | outline only                                                       | Not yet verified                       |

- "Stamp" animation (600 ms, `easing.out`) on first verification: scale 1.6→1, rotate −14°→0°, fade in, one ring
  ripple. Reduced motion: fade only.
- Sizes: sm 20, md 32, lg 64, xl 120 (logical px).
- "Verified" means the bytes are unchanged since registration; it does not mean the content is truthful (CLAUDE.md §11).

## TimeClaimChip

`TimeClaim {value, source, uncertaintySec?, note?}` (§8.3).

- Icon per source: DEVICE phone · SERVER server · TSA stamp · LEDGER blocks · EXIF camera · MANUAL pen · EXTERNAL globe.
- Text: time (+ date unless compact) + source label + `±2 s` / `±3 min` / `±1 h` if uncertainty is known.
- Tooltip explains the trust level of the source. DEVICE, EXIF and EXTERNAL are labelled as _claims_.
- Missing value → hatched chip "Time — missing".

## ProvenanceBadge

`Device-signed · StrongBox|TEE|Secure Enclave|Software` (shield) · `Web upload · server-attested` (upload) ·
`Derived from LV-EV-…` (branch) · `Imported` (download). Neutral outline pill; never coloured as a trust state.

## TruthTag

observed (solid neutral border, ledger icon, "Observed") · suggested (violet **dashed** border, sparkle-outline icon,
"Suggested") · confirmed (brass **double** border, check-seal icon, "Confirmed") · rejected (struck-through, 50 %
opacity) · missing (hatched, "Missing").

## OrgChip

Dot in `org.*` colour + "Police" / "FSL" / "Court".

## EvidenceCard

Grid (thumbnail on top) and list (single row) variants. Contents: thumbnail or media-type placeholder,
IntegritySeal (sm), code (mono), title, HashGlyph (sm) + short hash, ProvenanceBadge, TimeClaimChip (compact),
holder OrgChip, sensitivity marker.

- SEALED: no thumbnail is ever rendered; blurred placeholder + lock + "Sealed — approval required to view".
- RESTRICTED: shows a "Restricted" marker (download/export needs approval).

## CustodyChain (static in P1.0)

Vertical chain of links; each link is one ledger event: event type, actor (initials avatar + name), OrgChip,
TimeClaimChip (LEDGER source), short tx ID, TruthTag "Observed".

- **Gap**: broken link in `state.pending`, dashed rail, hatched note "Custody gap — no ledger record between …".
- **Correction**: annotation attached to the corrected link: "Corrected by CORRECTION · tx … — reason". The
  original link is never altered (append-only, §4.4).
