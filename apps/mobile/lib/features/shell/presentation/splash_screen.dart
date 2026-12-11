import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lawvault_mobile/app/router.dart';
import 'package:lawvault_mobile/core/design_system/components/brand_mark.dart';
import 'package:lawvault_mobile/core/design_system/lv_theme.dart';
import 'package:lawvault_mobile/core/design_system/tokens/lv_tokens.g.dart';
import 'package:lawvault_mobile/core/l10n.dart';
import 'package:lawvault_mobile/features/auth/application/auth_controller.dart';
import 'package:material_ui/material_ui.dart';

/// Branded splash: the seal stamps, the wordmark settles while the session is restored, then the app opens
/// (spec §19.6, §19.7). The router sends a signed-out user on to sign-in.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );
  var _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final reduce = context.reduceMotion;
    if (reduce) {
      _c.value = 1;
    } else {
      _c.forward();
    }
    unawaited(_open(Duration(milliseconds: reduce ? 600 : 1700)));
  }

  Future<void> _open(Duration minimum) async {
    await Future.wait([
      Future<void>.delayed(minimum),
      ref.read(authControllerProvider.notifier).restore(),
    ]);
    if (mounted) context.go(Routes.tasks);
  }

  @override
  void dispose() {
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
                            context.l10n.appTagline,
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
