import 'package:lawvault_mobile/core/design_system/lv_theme.dart';
import 'package:lawvault_mobile/core/design_system/tokens/lv_tokens.g.dart';
import 'package:lawvault_mobile/core/widgets/screen_header.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Capture placeholder: the viewfinder frame and shutter, disabled until P1.6.
class CaptureScreen extends StatelessWidget {
  const CaptureScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final lv = context.lv;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const ScreenHeader(eyebrow: 'Secure capture', title: 'Capture'),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(LvSpace.s6),
            child: Container(
              decoration: BoxDecoration(
                color: lv.bgSunken,
                borderRadius: BorderRadius.circular(LvRadius.rSheet),
                border: Border.all(color: lv.lineSubtle),
              ),
              child: CustomPaint(
                painter: _ViewfinderPainter(lv.brandBrass),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(LvSpace.s8),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      spacing: LvSpace.s3,
                      children: [
                        Icon(
                          LucideIcons.fingerprint,
                          size: 40,
                          color: lv.brandBrass,
                        ),
                        Text(
                          'Secure capture arrives in P1.6',
                          textAlign: TextAlign.center,
                          style: LvType.title.copyWith(color: lv.textPrimary),
                        ),
                        Text(
                          'Photos and video will be hashed (SHA-256) on this phone before they leave it, then signed with a hardware key (P2.1).',
                          textAlign: TextAlign.center,
                          style: LvType.bodyS.copyWith(color: lv.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: LvSpace.s6),
          child: Center(
            child: Semantics(
              button: true,
              enabled: false,
              label: 'Shutter (not available yet)',
              child: Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: lv.lineStrong, width: 4),
                ),
                padding: const EdgeInsets.all(6),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: lv.lineStrong,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ViewfinderPainter extends CustomPainter {
  const _ViewfinderPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const inset = 20.0;
    const arm = 28.0;
    final p = Paint()
      ..color = color
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final r = Rect.fromLTRB(
      inset,
      inset,
      size.width - inset,
      size.height - inset,
    );
    for (final (corner, dx, dy) in [
      (r.topLeft, 1.0, 1.0),
      (r.topRight, -1.0, 1.0),
      (r.bottomLeft, 1.0, -1.0),
      (r.bottomRight, -1.0, -1.0),
    ]) {
      canvas
        ..drawLine(corner, corner + Offset(arm * dx, 0), p)
        ..drawLine(corner, corner + Offset(0, arm * dy), p);
    }
  }

  @override
  bool shouldRepaint(_ViewfinderPainter old) => old.color != color;
}
