import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_locale.g.dart';

/// Where the chosen UI language is kept between launches (not a secret; the phone's keystore-backed storage is
/// simply what the app already has). Failures are ignored: the app then starts in English.
abstract interface class LocaleStore {
  Future<String?> read();
  Future<void> write(String languageCode);
}

class SecureLocaleStore implements LocaleStore {
  SecureLocaleStore([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  static const _key = 'lv.locale';
  final FlutterSecureStorage _storage;

  @override
  Future<String?> read() async {
    try {
      return await _storage.read(key: _key);
    } on Object {
      return null;
    }
  }

  @override
  Future<void> write(String languageCode) async {
    try {
      await _storage.write(key: _key, value: languageCode);
    } on Object {
      // Not remembered this time; the choice still applies until the app closes.
    }
  }
}

/// For tests.
class MemoryLocaleStore implements LocaleStore {
  MemoryLocaleStore([this.code]);
  String? code;

  @override
  Future<String?> read() async => code;

  @override
  Future<void> write(String languageCode) async => code = languageCode;
}

final Provider<LocaleStore> localeStoreProvider = Provider<LocaleStore>(
  (ref) => SecureLocaleStore(),
);

/// UI language. English is the default (and the reference text); Hindi and Kannada are drafts awaiting
/// native-speaker review, so they are used only when chosen on the Me screen, not from the phone's language.
/// The choice is remembered across restarts.
@Riverpod(keepAlive: true)
class AppLocale extends _$AppLocale {
  @override
  Locale build() {
    unawaited(_restore());
    return const Locale('en');
  }

  Future<void> _restore() async {
    final code = await ref.read(localeStoreProvider).read();
    if (code == null) return;
    final known = appLanguages.any((l) => l.locale.languageCode == code);
    if (known && state.languageCode != code) state = Locale(code);
  }

  Locale get locale => state;
  set locale(Locale value) {
    state = value;
    unawaited(ref.read(localeStoreProvider).write(value.languageCode));
  }
}

/// Languages offered on the Me screen, each named in its own script.
const appLanguages = <({Locale locale, String name, bool draft})>[
  (locale: Locale('en'), name: 'English', draft: false),
  (locale: Locale('hi'), name: 'हिन्दी', draft: true),
  (locale: Locale('kn'), name: 'ಕನ್ನಡ', draft: true),
];
