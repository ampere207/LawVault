import 'package:flutter/widgets.dart';

/// Diagonal hatching for missing / unknown data (spec §19.4). Never leave missing data blank.
class HatchPainter extends CustomPainter {
  const HatchPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color.withValues(alpha: 0.7)
      ..strokeWidth = 1;
    const step = 7.0;
    canvas
      ..save()
      ..clipRect(Offset.zero & size);
    for (var x = -size.height; x < size.width; x += step) {
      canvas.drawLine(Offset(x, size.height), Offset(x + size.height, 0), p);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(HatchPainter old) => old.color != color;
}

class Hatched extends StatelessWidget {
  const Hatched({required this.color, required this.child, super.key});

  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: HatchPainter(color), child: child);
}
