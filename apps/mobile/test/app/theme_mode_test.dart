import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lawvault_mobile/app/theme_mode.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test(
    'starts dark, restores a saved light theme and saves a toggle',
    () async {
      final store = MemoryThemeStore('light');
      final c = ProviderContainer(
        overrides: [themeStoreProvider.overrideWithValue(store)],
      );
      addTearDown(c.dispose);
      expect(c.read(appThemeModeProvider), ThemeMode.dark);
      await Future<void>.delayed(Duration.zero);
      expect(c.read(appThemeModeProvider), ThemeMode.light);

      c.read(appThemeModeProvider.notifier).toggle();
      await Future<void>.delayed(Duration.zero);
      expect(c.read(appThemeModeProvider), ThemeMode.dark);
      expect(store.mode, 'dark');
    },
  );

  test('ignores a saved value that is not a theme', () async {
    final c = ProviderContainer(
      overrides: [themeStoreProvider.overrideWithValue(MemoryThemeStore('x'))],
    );
    addTearDown(c.dispose);
    c.read(appThemeModeProvider);
    await Future<void>.delayed(Duration.zero);
    expect(c.read(appThemeModeProvider), ThemeMode.dark);
  });
}
