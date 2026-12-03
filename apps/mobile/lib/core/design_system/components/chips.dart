import 'package:lawvault_mobile/core/design_system/components/dashed_border.dart';
import 'package:lawvault_mobile/core/design_system/components/hatched.dart';
import 'package:lawvault_mobile/core/design_system/domain.dart';
import 'package:lawvault_mobile/core/design_system/format.dart';
import 'package:lawvault_mobile/core/design_system/lv_theme.dart';
import 'package:lawvault_mobile/core/design_system/tokens/lv_tokens.g.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

const _iconSm = 14.0;
const _chipHeight = 28.0;

class _Pill extends StatelessWidget {
  const _Pill({
    required this.children,
    this.border,
    this.fill,
    this.dashed = false,
    this.hatched = false,
  });

  final List<Widget> children;
  final Color? border;
  final Color? fill;
  final bool dashed;
  final bool hatched;

  @override
  Widget build(BuildContext context) {
    final lv = context.lv;
    final radius = BorderRadius.circular(LvRadius.rFull);
    Widget pill = Container(
      height: _chipHeight,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: radius,
        border: dashed || border == null ? null : Border.all(color: border!),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: children,
      ),
    );
    if (dashed) {
      pill = CustomPaint(
        foregroundPainter: DashedBorderPainter(
          color: border ?? lv.lineStrong,
          radius: _chipHeight / 2,
        ),
        child: pill,
      );
    }
    if (hatched) {
      pill = ClipRRect(
        borderRadius: radius,
        child: Hatched(color: lv.lineStrong, child: pill),
      );
    }
    return pill;
  }
}

// ------------------------------------------------------------------ TimeClaimChip

const timeSourceInfo = <TimeSource, ({String label, IconData icon, String trust})>{
  TimeSource.device: (
    label: 'Device',
    icon: LucideIcons.smartphone,
    trust:
        'Device clock: a claim made by the capturing phone, not proof. It may be wrong or altered.',
  ),
  TimeSource.server: (
    label: 'Server',
    icon: LucideIcons.server,
    trust: 'LawVault server clock when the item was received.',
  ),
  TimeSource.tsa: (
    label: 'TSA',
    icon: LucideIcons.stamp,
    trust:
        'RFC 3161 trusted timestamp: shows the hash existed at this time, independent of the device clock.',
  ),
  TimeSource.ledger: (
    label: 'Ledger',
    icon: LucideIcons.blocks,
    trust: 'Fabric transaction timestamp: when the ledger recorded this event.',
  ),
  TimeSource.exif: (
    label: 'EXIF',
    icon: LucideIcons.camera,
    trust: 'Embedded file metadata: easy to edit, so treat it as a claim.',
  ),
  TimeSource.manual: (
    label: 'Manual',
    icon: LucideIcons.penLine,
    trust: 'Entered by a person.',
  ),
  TimeSource.external: (
    label: 'External',
    icon: LucideIcons.globe,
    trust:
        'From an external system (for example a CCTV recorder clock): a claim.',
  ),
};

/// Time + source + uncertainty (docs/design-system.md#timeclaimchip).
class TimeClaimChip extends StatelessWidget {
  const TimeClaimChip({required this.claim, this.compact = false, super.key});

  final TimeClaim claim;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final lv = context.lv;
    final src = timeSourceInfo[claim.source]!;
    final text = LvType.bodyS.copyWith(color: lv.textPrimary);
    final muted = LvType.bodyS.copyWith(color: lv.textSecondary);

    final value = claim.value;
    if (value == null) {
      return _Pill(
        border: lv.lineStrong,
        dashed: true,
        hatched: true,
        children: [
          Icon(src.icon, size: _iconSm, color: lv.textSecondary),
          Text('Time — missing', style: muted),
        ],
      );
    }
    final unc = formatUncertainty(claim.uncertaintySec);
    return Tooltip(
      message:
          '${formatInstant(value)}\n${src.trust}${unc == null ? '' : '\nUncertainty $unc'}',
      triggerMode: TooltipTriggerMode.tap,
      child: Semantics(
        label:
            '${formatInstant(value)}, source ${src.label}${unc == null ? '' : ', uncertainty $unc'}',
        excludeSemantics: true,
        child: _Pill(
          border: lv.lineStrong,
          fill: lv.bgSunken,
          children: [
            Icon(src.icon, size: _iconSm, color: lv.textSecondary),
            // Ellipsis is a last resort on very narrow screens; tooltip + semantics keep the full value.
            Flexible(
              child: Text(
                formatInstant(value, compact: compact),
                style: text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Text('· ${src.label}', style: muted),
            if (unc != null)
              Text(
                unc,
                style: LvType.caption.copyWith(
                  fontFamily: LvFonts.mono,
                  color: lv.textSecondary,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ------------------------------------------------------------------ ProvenanceBadge

String provenanceText(Provenance p) => switch (p) {
  DeviceSigned(:final securityLevel) =>
    'Device-signed · ${switch (securityLevel) {
      SecurityLevel.strongBox => 'StrongBox',
      SecurityLevel.tee => 'TEE',
      SecurityLevel.secureEnclave => 'Secure Enclave',
      SecurityLevel.software => 'Software key',
    }}',
  WebUpload() => 'Web upload · server-attested',
  Derived(:final fromCode) => 'Derived from $fromCode',
  Imported() => 'Imported',
};

class ProvenanceBadge extends StatelessWidget {
  const ProvenanceBadge({required this.provenance, super.key});

  final Provenance provenance;

  @override
  Widget build(BuildContext context) {
    final lv = context.lv;
    final icon = switch (provenance) {
      DeviceSigned() => LucideIcons.shieldCheck,
      WebUpload() => LucideIcons.upload,
      Derived() => LucideIcons.gitBranch,
      Imported() => LucideIcons.download,
    };
    final style = provenance is Derived
        ? LvType.caption.copyWith(
            fontFamily: LvFonts.mono,
            color: lv.textSecondary,
          )
        : LvType.bodyS.copyWith(color: lv.textSecondary);
    return _Pill(
      border: lv.lineStrong,
      children: [
        Icon(icon, size: _iconSm, color: lv.textSecondary),
        Flexible(
          child: Text(
            provenanceText(provenance),
            style: style,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

// ------------------------------------------------------------------ TruthTag

/// Truth-level marker (spec §19.4).
class TruthTag extends StatelessWidget {
  const TruthTag({required this.level, this.label, super.key});

  final TruthLevel level;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final lv = context.lv;
    final caption = LvType.caption.copyWith(
      fontWeight: FontWeight.w500,
      color: lv.textPrimary,
    );
    Widget row(
      IconData icon,
      Color iconColor,
      String text, {
      TextStyle? style,
    }) => Row(
      mainAxisSize: MainAxisSize.min,
      spacing: LvSpace.s1,
      children: [
        Icon(icon, size: _iconSm, color: iconColor),
        Text(label ?? text, style: style ?? caption),
      ],
    );
    const pad = EdgeInsets.symmetric(horizontal: LvSpace.s2);
    final radius = BorderRadius.circular(LvRadius.rFull);
    switch (level) {
      case TruthLevel.observed:
        return Container(
          height: 24,
          padding: pad,
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(color: lv.truthObserved.withValues(alpha: 0.7)),
          ),
          child: row(LucideIcons.blocks, lv.textPrimary, 'Observed'),
        );
      case TruthLevel.suggested:
        return CustomPaint(
          foregroundPainter: DashedBorderPainter(
            color: lv.truthSuggested,
            radius: 12,
          ),
          child: Container(
            height: 24,
            padding: pad,
            child: row(LucideIcons.sparkles, lv.truthSuggested, 'Suggested'),
          ),
        );
      case TruthLevel.confirmed:
        return Container(
          padding: const EdgeInsets.all(1),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(color: lv.truthConfirmed),
          ),
          child: Container(
            height: 20,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(color: lv.truthConfirmed),
            ),
            child: row(LucideIcons.badgeCheck, lv.truthConfirmed, 'Confirmed'),
          ),
        );
      case TruthLevel.rejected:
        return Opacity(
          opacity: 0.8,
          child: Container(
            height: 24,
            padding: pad,
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(color: lv.lineStrong),
            ),
            child: row(
              LucideIcons.circleSlash,
              lv.textSecondary,
              'Rejected',
              style: caption.copyWith(
                color: lv.textSecondary,
                decoration: TextDecoration.lineThrough,
              ),
            ),
          ),
        );
      case TruthLevel.missing:
        return _Pill(
          border: lv.lineStrong,
          dashed: true,
          hatched: true,
          children: [
            Icon(
              LucideIcons.circleHelp,
              size: _iconSm,
              color: lv.textSecondary,
            ),
            Text(
              label ?? 'Missing',
              style: caption.copyWith(color: lv.textSecondary),
            ),
          ],
        );
    }
  }
}

// ------------------------------------------------------------------ OrgChip

class OrgChip extends StatelessWidget {
  const OrgChip({required this.org, super.key});

  final OrgCode org;

  @override
  Widget build(BuildContext context) {
    final lv = context.lv;
    final (label, dot) = switch (org) {
      OrgCode.police => ('Police', lv.orgPolice),
      OrgCode.fsl => ('FSL', lv.orgFsl),
      OrgCode.court => ('Court', lv.orgCourt),
    };
    return Container(
      height: 24,
      padding: const EdgeInsets.symmetric(horizontal: LvSpace.s2),
      decoration: BoxDecoration(
        color: lv.bgSunken,
        borderRadius: BorderRadius.circular(LvRadius.rFull),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          Container(
            width: LvSpace.s2,
            height: LvSpace.s2,
            decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
          ),
          Text(
            label,
            style: LvType.caption.copyWith(
              fontWeight: FontWeight.w500,
              color: lv.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
