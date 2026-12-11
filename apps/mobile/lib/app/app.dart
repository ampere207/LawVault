import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lawvault_mobile/app/app_locale.dart';
import 'package:lawvault_mobile/app/router.dart';
import 'package:lawvault_mobile/app/theme_mode.dart';
import 'package:lawvault_mobile/core/design_system/lv_theme.dart';
import 'package:lawvault_mobile/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class LawVaultApp extends ConsumerWidget {
  const LawVaultApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'LawVault',
      debugShowCheckedModeBanner: false,
      theme: buildLvTheme(Brightness.light),
      darkTheme: buildLvTheme(Brightness.dark),
      themeMode: ref.watch(appThemeModeProvider),
      routerConfig: ref.watch(routerProvider),
      locale: ref.watch(appLocaleProvider),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
    );
  }
}
