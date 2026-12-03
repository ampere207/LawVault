import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:lawvault_mobile/app/router.dart';
import 'package:lawvault_mobile/core/design_system/components/brand_mark.dart';
import 'package:lawvault_mobile/core/design_system/lv_theme.dart';
import 'package:lawvault_mobile/core/design_system/tokens/lv_tokens.g.dart';
import 'package:material_ui/material_ui.dart';

/// Branded splash: the seal stamps, the wordmark settles, then the app opens (spec §19.6, §19.7).
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );
  Timer? _next;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_next != null) return;
    final reduce = context.reduceMotion;
    if (reduce) {
      _c.value = 1;
    } else {
      _c.forward();
    }
    _next = Timer(Duration(milliseconds: reduce ? 600 : 1700), () {
      if (mounted) context.go(Routes.tasks);
    });
  }

  @override
  void dispose() {
    _next?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lv = context.lv;
    final seal = CurvedAnimation(
      parent: _c,
      curve: const Interval(0, 0.5, curve: LvMotion.easeOut),
    );
    final words = CurvedAnimation(
      parent: _c,
      curve: const Interval(0.45, 0.85, curve: LvMotion.easeOut),
    );
    return Scaffold(
      backgroundColor: lv.bgBase,
      body: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, -0.25),
                  radius: 0.9,
                  colors: [
                    lv.brandBrass.withValues(alpha: 0.16),
                    lv.bgBase.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
          Center(
            child: AnimatedBuilder(
              animation: _c,
              builder: (context, _) => Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Opacity(
                    opacity: seal.value,
                    child: Transform.rotate(
                      angle: (1 - seal.value) * -0.24,
                      child: Transform.scale(
                        scale: 1 + 0.6 * (1 - seal.value),
                        child: CustomPaint(
                          size: const Size.square(112),
                          painter: BrandSealPainter(lv),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: LvSpace.s6),
                  Opacity(
                    opacity: words.value,
                    child: Transform.translate(
                      offset: Offset(0, 8 * (1 - words.value)),
                      child: Column(
                        spacing: LvSpace.s2,
                        children: [
                          Text(
                            'LawVault',
                            style: LvType.displayXl.copyWith(
                              color: lv.textPrimary,
                            ),
                          ),
                          Text(
                            'Evidence, sealed at the source.',
                            style: LvType.body.copyWith(
                              color: lv.textSecondary,
                            ),
                          ),
                        ],
                      ),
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
