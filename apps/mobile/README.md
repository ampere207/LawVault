# lawvault_mobile (Flutter field app)

Android first, then iOS. No Flutter web build (ADR-001). Riverpod (codegen), go_router, design system in
`lib/core/design_system` generated from `packages/design-tokens`.

## Where things run (ADR-002)
The dev machine is Windows on ARM; Android build tools don't exist for Linux arm64, so:

| Task | Where | Command (from WSL, repo root) |
|---|---|---|
| analyze, unit + widget tests, codegen | WSL (`~/sdk/flutter`, 3.50.1) | `make test-mobile` |
| golden tests (generate + verify) | Windows (`D:\Desktop\Dev\Flutter Dev\lawvault`) | `make mobile-goldens` |
| debug APK | Windows | `make mobile-apk` |
| run on phone (USB or Wi-Fi adb) | Windows | `make mobile-run` |

`make mobile-sync` mirrors `apps/mobile` into `D:\Desktop\Dev\Flutter Dev\lawvault\apps\mobile` (uncommitted work included).

## Entry points
- `lib/main_dev.dart` — dev flavour, includes `/dev/gallery` (open it from **Me → Design system gallery**).
- `lib/main_prod.dart` / `lib/main.dart` — production flavour, no dev routes.

## Rules
Only tokens and design-system components (a test fails on raw `Colors.*` / `Color(0x…)`), business logic out of
widgets, heavy crypto in isolates, every screen has loading/empty/error/offline/permission-denied states.
