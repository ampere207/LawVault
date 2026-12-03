import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lawvault_mobile/app/app.dart';
import 'package:lawvault_mobile/app/config.dart';
import 'package:material_ui/material_ui.dart';

void bootstrap(AppConfig config) {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ProviderScope(
      overrides: [appConfigProvider.overrideWithValue(config)],
      child: const LawVaultApp(),
    ),
  );
}
