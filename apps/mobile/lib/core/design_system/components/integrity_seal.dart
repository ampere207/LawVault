import 'dart:math' as math;

import 'package:lawvault_mobile/core/design_system/domain.dart';
import 'package:lawvault_mobile/core/design_system/lv_theme.dart';
import 'package:lawvault_mobile/core/design_system/tokens/lv_tokens.g.dart';
import 'package:material_ui/material_ui.dart';

const integrityLabel = <IntegrityState, String>{
  IntegrityState.verified: 'Verified — matches the registered hash',
  IntegrityState.pending: 'Verification pending',
  IntegrityState.mismatch: 'Hash mismatch — escalated',
  IntegrityState.unavailable: 'Storage unavailable — not checked',
  IntegrityState.unverified: 'Not yet verified',
};

const _shortLabel = <IntegrityState, String>{
  IntegrityState.verified: 'Verified',
  IntegrityState.pending: 'Pending',
  IntegrityState.mismatch: 'Mismatch',
  IntegrityState.unavailable: 'Unavailable',
  IntegrityState.unverified: 'Unverified',
};

enum SealSize {
  sm(20),
  md(32),
  lg(64),
  xl(120);

  const SealSize(this.px);
  final double px;
}

/// Circular integrity seal (docs/design-system.md#integrityseal).
/// "Verified" means unchanged since registration — not that the content is truthful.
class IntegritySeal extends StatefulWidget {
  const IntegritySeal({
    required this.state,
    this.size = SealSize.md,
    this.stamp = false,
    this.withLabel = false,
    super.key,
  });

  final IntegrityState state;
  final SealSize size;
  final bool stamp;
  final bool withLabel;

  @override
  State<IntegritySeal> createState() => _IntegritySealState();
}

class _IntegritySealState extends State<IntegritySeal>
    with TickerProviderStateMixin {
  late final AnimationController _stamp = AnimationController(
    vsync: this,
    duration: LvMotion.seal,
  );
  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(IntegritySeal old) {
    super.didUpdateWidget(old);
    if (old.state != widget.state) _sync();
  }

  void _sync() {
    final reduce = context.reduceMotion;
    if (widget.stamp && widget.state == IntegrityState.verified && !reduce) {
      _stamp.forward(from: 0);
    } else {
      _stamp.value = 1;
    }
    if (widget.state == IntegrityState.pending && !reduce) {
      _spin.repeat();
    } else {
      _spin
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _stamp.dispose();
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lv = context.lv;
    final px = widget.size.px;
    final seal = AnimatedBuilder(
      animation: Listenable.merge([_stamp, _spin]),
      builder: (context, _) {
        final t = LvMotion.easeOut.transform(_stamp.value);
        return SizedBox(
          width: px,
          height: px,
          child: CustomPaint(
            painter: _RipplePainter(
              progress: widget.stamp ? _stamp.value : 1,
              color: lv.brandBrass,
            ),
            child: Opacity(
              opacity: t.clamp(0, 1),
              child: Transform.rotate(
                angle: (1 - t) * -14 * math.pi / 180,
                child: Transform.scale(
                  scale: 1 + 0.6 * (1 - t),
                  child: CustomPaint(
                    size: Size.square(px),
                    painter: _SealPainter(
                      state: widget.state,
                      colors: lv,
                      spin: _spin.value,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );

    return Semantics(
      label: 'Integrity: ${integrityLabel[widget.state]}',
      image: true,
      excludeSemantics: true,
      child: Tooltip(
        message: integrityLabel[widget.state],
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            seal,
            if (widget.withLabel) ...[
              const SizedBox(width: LvSpace.s2),
              Text(
                _shortLabel[widget.state]!,
                style: LvType.bodyS.copyWith(
                  fontWeight: FontWeight.w500,
                  color: lv.textPrimary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _RipplePainter extends CustomPainter {
  _RipplePainter({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    // Ripple runs over the last 45 % of the stamp.
    final p = ((progress - 0.55) / 0.45).clamp(0.0, 1.0);
    if (p <= 0 || p >= 1) return;
    final s = size.width / 100;
    canvas.drawCircle(
      size.center(Offset.zero),
      46 * s * (0.9 + 0.55 * p),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3 * s
        ..color = color.withValues(alpha: 0.8 * (1 - p)),
    );
  }

  @override
  bool shouldRepaint(_RipplePainter old) => old.progress != progress;
}

class _SealPainter extends CustomPainter {
  _SealPainter({required this.state, required this.colors, required this.spin});

  final IntegrityState state;
  final LvColors colors;
  final double spin;

  Paint _stroke(Color c, double w) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..color = c
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  Paint _fill(Color c) => Paint()..color = c;

  void _dashedCircle(
    Canvas canvas,
    double r,
    double dash,
    double gap,
    Paint p, {
    double rotation = 0,
  }) {
    final circumference = 2 * math.pi * r;
    final n = (circumference / (dash + gap)).floor();
    final step = 2 * math.pi / n;
    final sweep = step * dash / (dash + gap);
    for (var i = 0; i < n; i++) {
      canvas.drawArc(
        Rect.fromCircle(center: const Offset(50, 50), radius: r),
        rotation + i * step,
        sweep,
        false,
        p,
      );
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / 100);
    const c = Offset(50, 50);
    switch (state) {
      case IntegrityState.verified:
        canvas
          ..drawCircle(c, 46, _fill(colors.bgRaised))
          ..drawCircle(c, 46, _stroke(colors.brandBrass, 6))
          ..drawArc(
            Rect.fromCircle(center: c, radius: 46),
            -2.4,
            0.85,
            false,
            _stroke(colors.brandBrassSoft.withValues(alpha: 0.8), 1.2),
          );
        final tick = _stroke(colors.brandBrass, 1.6);
        for (var i = 0; i < 36; i++) {
          final a = i / 36 * 2 * math.pi;
          canvas.drawLine(
            c + Offset(math.cos(a), math.sin(a)) * 37,
            c + Offset(math.cos(a), math.sin(a)) * 40,
            tick,
          );
        }
        canvas
          ..drawCircle(
            c,
            30,
            _fill(colors.stateVerified.withValues(alpha: 0.15)),
          )
          ..drawCircle(c, 30, _stroke(colors.stateVerified, 2.5))
          ..drawPath(
            Path()
              ..moveTo(37, 51)
              ..lineTo(46, 60)
              ..lineTo(64, 40),
            _stroke(colors.stateVerified, 7),
          )
          ..drawPath(
            Path()
              ..moveTo(37, 49.5)
              ..lineTo(46, 58.5)
              ..lineTo(64, 38.5),
            _stroke(colors.textPrimary.withValues(alpha: 0.35), 1.2),
          );
      case IntegrityState.pending:
        canvas.drawCircle(c, 46, _fill(colors.bgRaised));
        _dashedCircle(
          canvas,
          46,
          10,
          8,
          _stroke(colors.statePending, 5),
          rotation: spin * 2 * math.pi,
        );
        canvas.drawCircle(c, 30, _stroke(colors.lineStrong, 2));
        for (final x in [38.0, 50.0, 62.0]) {
          canvas.drawCircle(Offset(x, 50), 4.5, _fill(colors.statePending));
        }
      case IntegrityState.mismatch:
        final crack = Path()
          ..moveTo(52, 2)
          ..lineTo(44, 24)
          ..lineTo(56, 38)
          ..lineTo(42, 56)
          ..lineTo(58, 70)
          ..lineTo(48, 98);
        canvas
          ..drawCircle(c, 46, _fill(colors.bgRaised))
          ..drawCircle(c, 46, _stroke(colors.stateMismatch, 6))
          ..drawCircle(
            c,
            30,
            _fill(colors.stateMismatch.withValues(alpha: 0.15)),
          )
          ..drawCircle(c, 30, _stroke(colors.stateMismatch, 2.5))
          ..drawPath(
            crack,
            _stroke(colors.bgBase, 5)..strokeJoin = StrokeJoin.bevel,
          )
          ..drawPath(
            crack,
            _stroke(colors.stateMismatch, 1.2)..strokeJoin = StrokeJoin.bevel,
          )
          ..drawRRect(
            RRect.fromRectAndRadius(
              const Rect.fromLTWH(66, 34, 7, 20),
              const Radius.circular(3.5),
            ),
            _fill(colors.stateMismatch),
          )
          ..drawCircle(const Offset(69.5, 63), 4, _fill(colors.stateMismatch));
      case IntegrityState.unavailable:
        canvas.drawCircle(c, 46, _fill(colors.bgRaised));
        _dashedCircle(canvas, 46, 1, 7, _stroke(colors.stateUnavailable, 4));
        final cloud = Path()
          ..moveTo(33, 62)
          ..lineTo(67, 62)
          ..arcToPoint(
            const Offset(67, 42),
            radius: const Radius.circular(10),
            clockwise: false,
          )
          ..arcToPoint(
            const Offset(40, 39),
            radius: const Radius.circular(14),
            clockwise: false,
          )
          ..arcToPoint(
            const Offset(33, 62),
            radius: const Radius.circular(11),
            clockwise: false,
          )
          ..close();
        canvas
          ..drawPath(cloud, _stroke(colors.stateUnavailable, 4))
          ..drawLine(
            const Offset(28, 28),
            const Offset(72, 72),
            _stroke(colors.stateUnavailable, 4),
          );
      case IntegrityState.unverified:
        canvas.drawCircle(c, 46, _stroke(colors.lineStrong, 4));
        _dashedCircle(canvas, 30, 4, 5, _stroke(colors.lineStrong, 2));
        canvas.drawLine(
          const Offset(40, 50),
          const Offset(60, 50),
          _stroke(colors.textTertiary, 4),
        );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SealPainter old) =>
      old.state != state || old.spin != spin || old.colors != colors;
}
