import 'package:lawvault_mobile/core/design_system/components/chips.dart';
import 'package:lawvault_mobile/core/design_system/components/hash_glyph.dart';
import 'package:lawvault_mobile/core/design_system/components/hatched.dart';
import 'package:lawvault_mobile/core/design_system/components/integrity_seal.dart';
import 'package:lawvault_mobile/core/design_system/domain.dart';
import 'package:lawvault_mobile/core/design_system/lv_theme.dart';
import 'package:lawvault_mobile/core/design_system/tokens/lv_tokens.g.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

class EvidenceSummary {
  const EvidenceSummary({
    required this.code,
    required this.title,
    required this.mediaType,
    required this.sha256,
    required this.integrity,
    required this.provenance,
    required this.capturedAt,
    required this.holderOrg,
    required this.sensitivity,
  });

  final String code;
  final String title;
  final MediaType mediaType;
  final String? sha256;
  final IntegrityState integrity;
  final Provenance provenance;
  final TimeClaim capturedAt;
  final OrgCode holderOrg;
  final Sensitivity sensitivity;
}

IconData _mediaIcon(MediaType m) => switch (m) {
  MediaType.image => LucideIcons.fileImage,
  MediaType.video => LucideIcons.fileVideo,
  MediaType.audio => LucideIcons.fileAudio,
  MediaType.document => LucideIcons.fileText,
  MediaType.log => LucideIcons.scrollText,
  MediaType.iot => LucideIcons.radio,
  MediaType.other => LucideIcons.file,
};

enum EvidenceCardVariant { grid, list }

/// Evidence summary card (docs/design-system.md#evidencecard). SEALED items never show a thumbnail.
class EvidenceCard extends StatelessWidget {
  const EvidenceCard({
    required this.evidence,
    this.variant = EvidenceCardVariant.grid,
    super.key,
  });

  final EvidenceSummary evidence;
  final EvidenceCardVariant variant;

  Widget _thumb(BuildContext context, {required bool small}) {
    final lv = context.lv;
    if (evidence.sensitivity == Sensitivity.sealed) {
      return Hatched(
        color: lv.lineStrong,
        child: Container(
          color: lv.bgSunken.withValues(alpha: 0.6),
          alignment: Alignment.center,
          padding: const EdgeInsets.all(LvSpace.s2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 6,
            children: [
              Icon(
                LucideIcons.lock,
                size: small ? LvSpace.s4 : LvSpace.s6,
                color: lv.textSecondary,
              ),
              if (!small)
                Text(
                  'Sealed — approval required to view',
                  textAlign: TextAlign.center,
                  style: LvType.caption.copyWith(color: lv.textSecondary),
                ),
            ],
          ),
        ),
      );
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: const Alignment(-0.4, -0.6),
          radius: 1.2,
          colors: [lv.bgOverlay, lv.bgSunken],
        ),
      ),
      child: Center(
        child: Icon(
          _mediaIcon(evidence.mediaType),
          size: LvSpace.s8,
          color: lv.textTertiary,
        ),
      ),
    );
  }

  Widget? _marker(BuildContext context) {
    final lv = context.lv;
    if (evidence.sensitivity == Sensitivity.normal) return null;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: LvSpace.s1,
      children: [
        Icon(LucideIcons.shieldAlert, size: 14, color: lv.statePending),
        Text(
          evidence.sensitivity == Sensitivity.sealed ? 'Sealed' : 'Restricted',
          style: LvType.caption.copyWith(
            fontWeight: FontWeight.w500,
            color: lv.textSecondary,
          ),
        ),
      ],
    );
  }

  BoxDecoration _cardDecoration(BuildContext context) => BoxDecoration(
    color: context.lv.bgRaised,
    borderRadius: BorderRadius.circular(LvRadius.rCard),
    border: Border.all(color: context.lv.lineSubtle),
    boxShadow: [
      BoxShadow(
        color: context.lv.elevationShadow,
        blurRadius: 2,
        offset: const Offset(0, 1),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final lv = context.lv;
    final e = evidence;
    final code = Text(
      e.code,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: LvType.caption.copyWith(
        fontFamily: LvFonts.mono,
        color: lv.textSecondary,
      ),
    );
    final marker = _marker(context);

    if (variant == EvidenceCardVariant.list) {
      return Semantics(
        container: true,
        label: '${e.code} ${e.title}',
        child: Container(
          padding: const EdgeInsets.all(LvSpace.s3),
          decoration: _cardDecoration(context),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: LvSpace.s3,
            children: [
              // Seal sits on the thumbnail so the text column keeps the full width on phones.
              SizedBox.square(
                dimension: 64,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fill(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(LvRadius.rInput),
                        child: _thumb(context, small: true),
                      ),
                    ),
                    Positioned(
                      right: -6,
                      bottom: -6,
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: lv.bgRaised,
                          shape: BoxShape.circle,
                        ),
                        child: IntegritySeal(state: e.integrity),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 6,
                  children: [
                    Row(
                      spacing: LvSpace.s2,
                      children: [
                        Flexible(child: code),
                        ?marker,
                      ],
                    ),
                    Text(
                      e.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: LvType.body.copyWith(
                        fontWeight: FontWeight.w500,
                        color: lv.textPrimary,
                      ),
                    ),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        TimeClaimChip(claim: e.capturedAt, compact: true),
                        OrgChip(org: e.holderOrg),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Semantics(
      container: true,
      label: '${e.code} ${e.title}',
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: _cardDecoration(context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            AspectRatio(
              aspectRatio: 4 / 3,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _thumb(context, small: false),
                  Positioned(
                    top: LvSpace.s2,
                    left: LvSpace.s2,
                    child: Container(
                      padding: const EdgeInsets.all(LvSpace.s1),
                      decoration: BoxDecoration(
                        color: lv.bgBase.withValues(alpha: 0.7),
                        shape: BoxShape.circle,
                      ),
                      child: IntegritySeal(state: e.integrity),
                    ),
                  ),
                  Positioned(
                    top: LvSpace.s2,
                    right: LvSpace.s2,
                    child: OrgChip(org: e.holderOrg),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(LvSpace.s4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: LvSpace.s3,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 2,
                    children: [
                      Row(
                        children: [
                          Expanded(child: code),
                          ?marker,
                        ],
                      ),
                      Text(
                        e.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: LvType.heading.copyWith(color: lv.textPrimary),
                      ),
                    ],
                  ),
                  HashGlyph(sha256: e.sha256, size: HashGlyphSize.sm),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      TimeClaimChip(claim: e.capturedAt, compact: true),
                      ProvenanceBadge(provenance: e.provenance),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
