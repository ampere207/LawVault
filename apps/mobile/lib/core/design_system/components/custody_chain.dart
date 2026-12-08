import 'package:lawvault_mobile/core/design_system/components/chips.dart';
import 'package:lawvault_mobile/core/design_system/components/dashed_border.dart';
import 'package:lawvault_mobile/core/design_system/components/hatched.dart';
import 'package:lawvault_mobile/core/design_system/domain.dart';
import 'package:lawvault_mobile/core/design_system/hash_glyph_logic.dart';
import 'package:lawvault_mobile/core/design_system/lv_theme.dart';
import 'package:lawvault_mobile/core/design_system/tokens/lv_tokens.g.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

sealed class CustodyItem {
  const CustodyItem(this.id);
  final String id;
}

class CustodyLink extends CustodyItem {
  const CustodyLink({
    required String id,
    required this.type,
    required this.actorName,
    required this.actorOrg,
    required this.at,
    required this.txId,
    this.summary,
    this.correction,
  }) : super(id);

  final String type;
  final String actorName;
  final OrgCode actorOrg;
  final TimeClaim at;
  final String txId;
  final String? summary;
  final ({String txId, String reason})? correction;
}

class CustodyGap extends CustodyItem {
  const CustodyGap({required String id, required this.between}) : super(id);
  final String between;
}

const _eventLabel = {
  'REGISTERED': 'Registered',
  'TRANSFER_INITIATED': 'Transfer initiated',
  'TRANSFER_ACCEPTED': 'Transfer accepted',
  'EXAMINATION_STARTED': 'Examination started',
  'EXAMINATION_COMPLETED': 'Examination completed',
  'INTEGRITY_VERIFIED': 'Integrity verified',
  'INTEGRITY_FAILED': 'Integrity check failed',
  'RECOVERED_FROM_REPLICA': 'Stored copy restored',
  'SUBMITTED_TO_COURT': 'Submitted to court',
  'COURT_ACKNOWLEDGED': 'Court acknowledged',
};

String _initials(String name) => name
    .split(RegExp(r'\s+'))
    .where((p) => RegExp('^[A-Za-z]').hasMatch(p))
    .toList()
    .reversed
    .take(2)
    .toList()
    .reversed
    .map((p) => p[0].toUpperCase())
    .join();

/// Chain-of-custody timeline styled as chain links (docs/design-system.md#custodychain). Static in P1.0.
class CustodyChain extends StatelessWidget {
  const CustodyChain({required this.items, super.key});

  final List<CustodyItem> items;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Chain of custody',
      container: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < items.length; i++)
            switch (items[i]) {
              final CustodyLink l => _LinkRow(
                link: l,
                last: i == items.length - 1,
              ),
              final CustodyGap g => _GapRow(
                gap: g,
                last: i == items.length - 1,
              ),
            },
        ],
      ),
    );
  }
}

class _ChainLinkPainter extends CustomPainter {
  const _ChainLinkPainter(this.color, this.hole);
  final Color color;
  final Color hole;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(3, 2, 16, 30),
          const Radius.circular(8),
        ),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = color,
      )
      ..drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(8, 9, 6, 16),
          const Radius.circular(3),
        ),
        Paint()..color = hole,
      );
  }

  @override
  bool shouldRepaint(_ChainLinkPainter old) => old.color != color;
}

class _Rail extends StatelessWidget {
  const _Rail({this.broken = false});
  final bool broken;

  @override
  Widget build(BuildContext context) {
    final lv = context.lv;
    return Expanded(
      child: broken
          ? CustomPaint(
              painter: _DashedLinePainter(lv.statePending),
              child: const SizedBox(width: 2),
            )
          : Container(width: 2, color: lv.lineStrong),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  const _DashedLinePainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 2;
    for (var y = 0.0; y < size.height; y += 7) {
      canvas.drawLine(
        Offset(1, y),
        Offset(1, (y + 4).clamp(0, size.height)),
        p,
      );
    }
  }

  @override
  bool shouldRepaint(_DashedLinePainter old) => old.color != color;
}

class _LinkRow extends StatelessWidget {
  const _LinkRow({required this.link, required this.last});
  final CustodyLink link;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final lv = context.lv;
    final orgColor = switch (link.actorOrg) {
      OrgCode.police => lv.orgPolice,
      OrgCode.fsl => lv.orgFsl,
      OrgCode.court => lv.orgCourt,
    };
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 28,
            child: Column(
              children: [
                CustomPaint(
                  size: const Size(22, 34),
                  painter: _ChainLinkPainter(lv.brandBrass, lv.bgBase),
                ),
                if (!last) const _Rail() else const Spacer(),
              ],
            ),
          ),
          const SizedBox(width: LvSpace.s3),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: last ? 0 : 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: LvSpace.s2,
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: lv.bgRaised,
                      borderRadius: BorderRadius.circular(LvRadius.rCard),
                      border: Border.all(color: lv.lineSubtle),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 10,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                _eventLabel[link.type] ?? link.type,
                                style: LvType.body.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: lv.textPrimary,
                                ),
                              ),
                            ),
                            const TruthTag(level: TruthLevel.observed),
                          ],
                        ),
                        Wrap(
                          spacing: LvSpace.s2,
                          runSpacing: LvSpace.s2,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Container(
                              width: 28,
                              height: 28,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: lv.bgSunken,
                                shape: BoxShape.circle,
                                border: Border.all(color: orgColor, width: 2),
                              ),
                              child: Text(
                                _initials(link.actorName),
                                style: LvType.caption.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: lv.textPrimary,
                                ),
                              ),
                            ),
                            Text(
                              link.actorName,
                              style: LvType.bodyS.copyWith(
                                color: lv.textPrimary,
                              ),
                            ),
                            OrgChip(org: link.actorOrg),
                            TimeClaimChip(claim: link.at),
                          ],
                        ),
                        if (link.summary != null)
                          Text(
                            link.summary!,
                            style: LvType.bodyS.copyWith(
                              color: lv.textSecondary,
                            ),
                          ),
                        Text(
                          'tx ${shortHash(link.txId, head: 8, tail: 6)}',
                          style: LvType.caption.copyWith(
                            fontFamily: LvFonts.mono,
                            color: lv.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (link.correction != null)
                    Container(
                      margin: const EdgeInsets.only(left: LvSpace.s4),
                      padding: const EdgeInsets.symmetric(
                        horizontal: LvSpace.s3,
                        vertical: LvSpace.s2,
                      ),
                      decoration: BoxDecoration(
                        color: lv.bgSunken,
                        borderRadius: BorderRadius.circular(LvRadius.rInput),
                        border: Border.all(color: lv.lineSubtle),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: LvSpace.s2,
                        children: [
                          Icon(
                            LucideIcons.cornerDownRight,
                            size: LvSpace.s4,
                            color: lv.textSecondary,
                          ),
                          Expanded(
                            child: Text.rich(
                              TextSpan(
                                style: LvType.bodyS.copyWith(
                                  color: lv.textSecondary,
                                ),
                                children: [
                                  const TextSpan(text: 'Corrected by '),
                                  TextSpan(
                                    text: 'CORRECTION',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w500,
                                      color: lv.textPrimary,
                                    ),
                                  ),
                                  TextSpan(
                                    text:
                                        ' · tx ${shortHash(link.correction!.txId, head: 8, tail: 6)}',
                                    style: const TextStyle(
                                      fontFamily: LvFonts.mono,
                                      fontSize: 12,
                                    ),
                                  ),
                                  TextSpan(
                                    text:
                                        ' — ${link.correction!.reason}. The original record is unchanged.',
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GapRow extends StatelessWidget {
  const _GapRow({required this.gap, required this.last});
  final CustodyGap gap;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final lv = context.lv;
    return Semantics(
      label: 'Custody gap',
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: 28,
              child: Column(
                children: [
                  const _Rail(broken: true),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: LvSpace.s1),
                    child: Icon(
                      LucideIcons.unlink,
                      size: 20,
                      color: lv.statePending,
                    ),
                  ),
                  if (!last) const _Rail(broken: true) else const Spacer(),
                ],
              ),
            ),
            const SizedBox(width: LvSpace.s3),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(LvRadius.rCard),
                  child: CustomPaint(
                    foregroundPainter: DashedBorderPainter(
                      color: lv.statePending,
                      radius: LvRadius.rCard,
                    ),
                    child: Hatched(
                      color: lv.lineStrong,
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: LvSpace.s2,
                          children: [
                            Icon(
                              LucideIcons.triangleAlert,
                              size: LvSpace.s4,
                              color: lv.statePending,
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                spacing: 2,
                                children: [
                                  Text(
                                    'Custody gap',
                                    style: LvType.body.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: lv.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    'No ledger record ${gap.between}. Shown as missing — not inferred.',
                                    style: LvType.bodyS.copyWith(
                                      color: lv.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
