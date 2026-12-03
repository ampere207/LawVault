import 'package:flutter_riverpod/flutter_riverpod.dart';

enum Flavor { dev, prod }

class AppConfig {
  const AppConfig({required this.flavor});

  final Flavor flavor;

  /// The `/dev/gallery` design-system route exists only in dev builds.
  bool get devRoutes => flavor == Flavor.dev;
}

/// Overridden in `main_dev.dart` / `main_prod.dart`.
final appConfigProvider = Provider<AppConfig>(
  (ref) => const AppConfig(flavor: Flavor.prod),
);
