import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lawvault_mobile/app/theme_mode.dart';
import 'package:lawvault_mobile/core/design_system/components/chips.dart';
import 'package:lawvault_mobile/core/design_system/components/custody_chain.dart';
import 'package:lawvault_mobile/core/design_system/components/evidence_card.dart';
import 'package:lawvault_mobile/core/design_system/components/hash_glyph.dart';
import 'package:lawvault_mobile/core/design_system/components/integrity_seal.dart';
import 'package:lawvault_mobile/core/design_system/domain.dart';
import 'package:lawvault_mobile/core/design_system/lv_theme.dart';
import 'package:lawvault_mobile/core/design_system/samples.dart';
import 'package:lawvault_mobile/core/design_system/tokens/lv_tokens.g.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// `/dev/gallery` — the mobile counterpart of Storybook (dev builds only). Same components, same sample data.
class GalleryScreen extends ConsumerWidget {
  const GalleryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lv = context.lv;
    final dark = ref.watch(appThemeModeProvider) == ThemeMode.dark;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Design system'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: lv.lineSubtle),
        ),
        actions: [
          IconButton(
            tooltip: dark
                ? 'Switch to light (Paper Record)'
                : 'Switch to dark (Midnight Ledger)',
            icon: Icon(dark ? LucideIcons.sun : LucideIcons.moon),
            onPressed: () => ref.read(appThemeModeProvider.notifier).toggle(),
          ),
        ],
      ),
      body: const GalleryBody(),
    );
  }
}

/// Scrollable body, also used directly by golden tests.
class GalleryBody extends StatelessWidget {
  const GalleryBody({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= LvSize.tabletBreakpoint;
        final cards = sampleEvidence
            .take(2)
            .map((e) => EvidenceCard(evidence: e))
            .toList();
        return ListView(
          padding: EdgeInsets.fromLTRB(
            wide ? LvSpace.s8 : LvSpace.s4,
            LvSpace.s6,
            wide ? LvSpace.s8 : LvSpace.s4,
            LvSpace.s16,
          ),
          children: [
            const GallerySection(title: 'Colours', child: _Swatches()),
            const GallerySection(
              title: 'HashGlyph',
              note:
                  'Tap to copy. Compare mode highlights the cell that differs.',
              child: HashGlyphDemo(),
            ),
            const GallerySection(
              title: 'IntegritySeal',
              note: 'Tap a seal to replay the 600 ms stamp.',
              child: SealDemo(),
            ),
            const GallerySection(
              title: 'TimeClaimChip',
              note: 'Device time is a claim. Tap a chip for its trust level.',
              child: TimeChipDemo(),
            ),
            const GallerySection(
              title: 'Provenance, truth & orgs',
              child: BadgeDemo(),
            ),
            GallerySection(
              title: 'EvidenceCard',
              note: 'Sealed items never show a thumbnail.',
              child: Column(
                spacing: LvSpace.s3,
                children: [
                  if (wide)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: LvSpace.s4,
                      children: [for (final c in cards) Expanded(child: c)],
                    )
                  else
                    cards.first,
                  for (final e in sampleEvidence)
                    EvidenceCard(
                      evidence: e,
                      variant: EvidenceCardVariant.list,
                    ),
                ],
              ),
            ),
            GallerySection(
              title: 'CustodyChain',
              note: 'Static in P1.0; live from the ledger in P1.4.',
              child: CustodyChain(items: sampleCustody),
            ),
          ],
        );
      },
    );
  }
}

class GallerySection extends StatelessWidget {
  const GallerySection({
    required this.title,
    required this.child,
    this.note,
    super.key,
  });

  final String title;
  final String? note;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final lv = context.lv;
    return Padding(
      padding: const EdgeInsets.only(bottom: LvSpace.s8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: LvSpace.s3,
        children: [
          Text(title, style: LvType.title.copyWith(color: lv.textPrimary)),
          if (note != null)
            Text(note!, style: LvType.bodyS.copyWith(color: lv.textSecondary)),
          child,
        ],
      ),
    );
  }
}

class _Swatches extends StatelessWidget {
  const _Swatches();

  @override
  Widget build(BuildContext context) {
    final lv = context.lv;
    final swatches = <(String, Color)>[
      ('bg.base', lv.bgBase),
      ('bg.raised', lv.bgRaised),
      ('bg.overlay', lv.bgOverlay),
      ('brand.brass', lv.brandBrass),
      ('state.verified', lv.stateVerified),
      ('state.mismatch', lv.stateMismatch),
      ('state.pending', lv.statePending),
      ('state.unavailable', lv.stateUnavailable),
      ('truth.suggested', lv.truthSuggested),
      ('org.police', lv.orgPolice),
      ('org.fsl', lv.orgFsl),
      ('org.court', lv.orgCourt),
    ];
    return Wrap(
      spacing: LvSpace.s2,
      runSpacing: LvSpace.s2,
      children: [
        for (final (name, color) in swatches)
          SizedBox(
            width: 104,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: LvSpace.s1,
              children: [
                Container(
                  height: 36,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(LvRadius.rInput),
                    border: Border.all(color: lv.lineSubtle),
                  ),
                ),
                Text(
                  name,
                  style: LvType.caption.copyWith(color: lv.textSecondary),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class HashGlyphDemo extends StatelessWidget {
  const HashGlyphDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final lv = context.lv;
    final label = LvType.caption.copyWith(
      color: lv.textSecondary,
      letterSpacing: 1,
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: LvSpace.s3,
      children: [
        const Wrap(
          spacing: LvSpace.s4,
          runSpacing: LvSpace.s3,
          crossAxisAlignment: WrapCrossAlignment.end,
          children: [
            HashGlyph(sha256: sampleHashA, size: HashGlyphSize.sm),
            HashGlyph(sha256: sampleHashA),
            HashGlyph(sha256: sampleHashC, size: HashGlyphSize.lg),
          ],
        ),
        Wrap(
          spacing: LvSpace.s6,
          runSpacing: LvSpace.s3,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: LvSpace.s2,
              children: [
                Text('REGISTERED', style: label),
                const HashGlyph(sha256: sampleHashA, compareWith: sampleHashB),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: LvSpace.s2,
              children: [
                Text('PRESENTED FILE', style: label),
                const HashGlyph(sha256: sampleHashB, compareWith: sampleHashA),
              ],
            ),
          ],
        ),
        const HashGlyph(sha256: null),
      ],
    );
  }
}

class SealDemo extends StatefulWidget {
  const SealDemo({super.key});

  @override
  State<SealDemo> createState() => _SealDemoState();
}

class _SealDemoState extends State<SealDemo> {
  int _replay = 0;

  @override
  Widget build(BuildContext context) {
    final lv = context.lv;
    return Wrap(
      spacing: LvSpace.s3,
      runSpacing: LvSpace.s3,
      children: [
        for (final s in IntegrityState.values)
          GestureDetector(
            onTap: s == IntegrityState.verified
                ? () => setState(() => _replay++)
                : null,
            child: Container(
              width: 104,
              padding: const EdgeInsets.symmetric(
                vertical: LvSpace.s3,
                horizontal: LvSpace.s2,
              ),
              decoration: BoxDecoration(
                color: lv.bgRaised,
                borderRadius: BorderRadius.circular(LvRadius.rCard),
                border: Border.all(color: lv.lineSubtle),
              ),
              child: Column(
                spacing: LvSpace.s2,
                children: [
                  IntegritySeal(
                    key: s == IntegrityState.verified
                        ? ValueKey(_replay)
                        : null,
                    state: s,
                    size: SealSize.lg,
                    stamp: s == IntegrityState.verified && _replay > 0,
                  ),
                  Text(
                    s.name.toUpperCase(),
                    style: LvType.caption.copyWith(
                      fontWeight: FontWeight.w600,
                      color: lv.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class TimeChipDemo extends StatelessWidget {
  const TimeChipDemo({super.key});

  @override
  Widget build(BuildContext context) {
    const rows = <(TimeSource, double?)>[
      (TimeSource.device, 2),
      (TimeSource.server, 0),
      (TimeSource.tsa, 1),
      (TimeSource.ledger, null),
      (TimeSource.exif, 3600),
      (TimeSource.manual, 300),
      (TimeSource.external, 45),
    ];
    return Wrap(
      spacing: LvSpace.s2,
      runSpacing: LvSpace.s2,
      children: [
        for (final (s, u) in rows)
          TimeClaimChip(claim: at('2026-03-14T08:33:22Z', s, u), compact: true),
        const TimeClaimChip(
          claim: TimeClaim(value: null, source: TimeSource.exif),
        ),
        TimeClaimChip(claim: at('2026-03-14T08:33:22Z', TimeSource.device, 2)),
      ],
    );
  }
}

class BadgeDemo extends StatelessWidget {
  const BadgeDemo({super.key});

  @override
  Widget build(BuildContext context) => const Wrap(
    spacing: LvSpace.s2,
    runSpacing: LvSpace.s2,
    children: [
      ProvenanceBadge(provenance: DeviceSigned(SecurityLevel.strongBox)),
      ProvenanceBadge(provenance: WebUpload()),
      ProvenanceBadge(provenance: Derived('LV-EV-2026-000123')),
      ProvenanceBadge(provenance: Imported()),
      TruthTag(level: TruthLevel.observed),
      TruthTag(level: TruthLevel.suggested),
      TruthTag(level: TruthLevel.confirmed),
      TruthTag(level: TruthLevel.rejected),
      TruthTag(level: TruthLevel.missing),
      OrgChip(org: OrgCode.police),
      OrgChip(org: OrgCode.fsl),
      OrgChip(org: OrgCode.court),
    ],
  );
}
