# ADR-002: Toolchain pins — Node 24 LTS, TypeScript 6.0, ESLint 9; Windows-hosted Android builds

- **Status:** Accepted
- **Date:** 2026-12-03
- **Milestone:** P1.0
- **Spec sections affected:** §5.1 (Core API row), §23.1

## Context

1. Spec §5.1 names **Node.js 22 LTS**. At setup (2026-12-03) Node 24 is the Active LTS line and is already
   installed on the team's machines; Node 22 is in maintenance.
2. The npm `latest` tag for TypeScript is **7.0.2**, but `typescript-eslint` 8.74 declares
   `typescript >=4.8.4 <6.1.0` as its peer range (checked with `npm view` on 2026-12-03).
3. ESLint 10 is current, but `eslint-plugin-jsx-a11y` 6.10.2 declares `eslint ^3 … ^9`. jsx-a11y is required
   by spec §25.
4. The Prisma npm `latest` tag points at `8.0.0-rc.36` (a release candidate); the previous stable is 7.10.1.
5. The primary development machine is **Windows 11 on ARM64** with WSL2 Ubuntu **arm64**. Google does not
   ship Android SDK build tools (aapt2, emulator) for Linux arm64, so APKs cannot be built inside WSL.

## Decision

- **Node 24 LTS** (`.nvmrc`, `engines`), Docker base image `node:24-slim`.
- **TypeScript `~6.0.3`** until typescript-eslint supports 7.x.
- **ESLint `^9.39`** (flat config) until jsx-a11y supports 10.
- **Prisma 7.10.x** (last stable) when the schema arrives in P1.1; do not use the 8.0 RC.
- **Flutter 3.50.1** pinned on both hosts. Android builds, `flutter run` and **golden tests run on Windows**
  (x64 Android tools via Windows-on-ARM emulation). WSL runs `flutter analyze`, unit/widget tests and code
  generation with its own Flutter 3.50.1 at `~/sdk/flutter`. CI runs the golden job on `windows-latest` so
  goldens are compared on the same OS family that generated them.
- Test device: a physical Android 12 (API 31) phone over USB or Wi-Fi adb. App `minSdk` = 26.

## Consequences

- Spec §5.1 updated to "Node.js 24 LTS" in the same change.
- Revisit TypeScript 7 / ESLint 10 when the lint plugins catch up (track in PROGRESS.md).
- Mobile workflow needs a Windows clone (`D:\Desktop\Dev\Flutter Dev\lawvault`) synced from the WSL repo; `make mobile-run` and
  `make mobile-goldens` wrap that.

## Alternatives considered

- Node 22 per spec — works, but shorter support window and requires an extra install.
- TypeScript 7 without typescript-eslint type-aware rules — loses lint coverage required by §25.
- Building Android in WSL with community arm64 build-tools — unofficial binaries, fragile.
