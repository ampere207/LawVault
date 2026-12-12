import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lawvault_mobile/app/app_locale.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test(
    'starts in English, restores a saved choice and saves a new one',
    () async {
      final store = MemoryLocaleStore('kn');
      final c = ProviderContainer(
        overrides: [localeStoreProvider.overrideWithValue(store)],
      );
      addTearDown(c.dispose);
      expect(c.read(appLocaleProvider), const Locale('en'));
      await Future<void>.delayed(Duration.zero);
      expect(c.read(appLocaleProvider), const Locale('kn'));

      c.read(appLocaleProvider.notifier).locale = const Locale('hi');
      await Future<void>.delayed(Duration.zero);
      expect(store.code, 'hi');
    },
  );

  test('ignores a saved value that is not an offered language', () async {
    final c = ProviderContainer(
      overrides: [
        localeStoreProvider.overrideWithValue(MemoryLocaleStore('fr')),
      ],
    );
    addTearDown(c.dispose);
    c.read(appLocaleProvider);
    await Future<void>.delayed(Duration.zero);
    expect(c.read(appLocaleProvider), const Locale('en'));
  });
}
