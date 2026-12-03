import 'package:lawvault_mobile/core/design_system/lv_theme.dart';
import 'package:lawvault_mobile/core/design_system/tokens/lv_tokens.g.dart';
import 'package:material_ui/material_ui.dart';

/// LawVault seal mark + wordmark (same artwork as the web BrandMark).
class BrandMark extends StatelessWidget {
  const BrandMark({this.size = 28, this.withWordmark = true, super.key});

  final double size;
  final bool withWordmark;

  @override
  Widget build(BuildContext context) {
    final lv = context.lv;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 10,
      children: [
        CustomPaint(size: Size.square(size), painter: BrandSealPainter(lv)),
        if (withWordmark)
          Text(
            'LawVault',
            style: LvType.heading.copyWith(
              fontFamily: LvFonts.display,
              color: lv.textPrimary,
              letterSpacing: -0.2,
            ),
          ),
      ],
    );
  }
}

class BrandSealPainter extends CustomPainter {
  const BrandSealPainter(this.lv);
  final LvColors lv;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / 64);
    const c = Offset(32, 32);
    final stroke = Paint()..style = PaintingStyle.stroke;
    canvas
      ..drawCircle(c, 29, Paint()..color = lv.bgRaised)
      ..drawCircle(
        c,
        29,
        stroke
          ..strokeWidth = 4
          ..color = lv.brandBrass,
      );
    // dotted inner ring
    final dot = Paint()..color = lv.brandBrass;
    for (var i = 0; i < 26; i++) {
      final a = i / 26 * 6.283185307179586;
      canvas.drawCircle(c + Offset.fromDirection(a, 21), 0.8, dot);
    }
    canvas
      ..drawPath(
        Path()
          ..moveTo(22, 33)
          ..lineTo(29, 40)
          ..lineTo(43, 24),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = lv.stateVerified,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(BrandSealPainter old) => old.lv != lv;
}
