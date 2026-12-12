import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lawvault_mobile/app/app.dart';
import 'package:lawvault_mobile/app/config.dart';
import 'package:lawvault_mobile/features/queue/application/background_sync.dart';
import 'package:material_ui/material_ui.dart';

void bootstrap(AppConfig config) {
  WidgetsFlutterBinding.ensureInitialized();
  // Background sync of the offline queue (P2.2); a failure here must not stop the app.
  unawaited(
    registerBackgroundSync(
      config.apiBaseUrl,
      devRootCa: config.devRootCa,
    ).catchError((Object _) {}),
  );
  runApp(
    ProviderScope(
      overrides: [appConfigProvider.overrideWithValue(config)],
      child: const LawVaultApp(),
    ),
  );
}
