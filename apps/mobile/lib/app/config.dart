import 'package:flutter_riverpod/flutter_riverpod.dart';

enum Flavor { dev, prod }

class AppConfig {
  const AppConfig({
    required this.flavor,
    required this.apiBaseUrl,
    this.devRootCa = '',
  });

  final Flavor flavor;

  /// Base URL of the API including `/api/v1`. Dev builds default to the phone's own 127.0.0.1:3000, which
  /// `make mobile-run` forwards to the dev stack with `adb reverse`. Override with
  /// `--dart-define=API_BASE_URL=...`.
  final String apiBaseUrl;

  /// Dev only: the dev stack's local CA (base64 PEM) for HTTPS over the hotspot; empty in release builds.
  final String devRootCa;

  /// The `/dev/gallery` design-system route exists only in dev builds.
  bool get devRoutes => flavor == Flavor.dev;
}

/// Overridden in `main_dev.dart` / `main_prod.dart`.
final appConfigProvider = Provider<AppConfig>(
  (ref) => const AppConfig(flavor: Flavor.prod, apiBaseUrl: ''),
);
