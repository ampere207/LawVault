import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'theme_mode.g.dart';

/// Where the chosen theme is kept between launches (not a secret; the same storage as the language choice).
/// Failures are ignored: the app then starts dark.
abstract interface class ThemeStore {
  Future<String?> read();
  Future<void> write(String mode);
}

class SecureThemeStore implements ThemeStore {
  SecureThemeStore([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  static const _key = 'lv.theme';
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
  Future<void> write(String mode) async {
    try {
      await _storage.write(key: _key, value: mode);
    } on Object {
      // Not remembered this time; the theme still applies until the app closes.
    }
  }
}

/// For tests.
class MemoryThemeStore implements ThemeStore {
  MemoryThemeStore([this.mode]);
  String? mode;

  @override
  Future<String?> read() async => mode;

  @override
  Future<void> write(String value) async => mode = value;
}

final Provider<ThemeStore> themeStoreProvider = Provider<ThemeStore>(
  (ref) => SecureThemeStore(),
);

/// Dark ("Midnight Ledger") is the default; light is "Paper Record" (spec §19.2). The choice is remembered.
@Riverpod(keepAlive: true)
class AppThemeMode extends _$AppThemeMode {
  @override
  ThemeMode build() {
    unawaited(_restore());
    return ThemeMode.dark;
  }

  Future<void> _restore() async {
    final saved = await ref.read(themeStoreProvider).read();
    final mode = switch (saved) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => null,
    };
    if (mode != null && state != mode) state = mode;
  }

  void toggle() {
    state = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    unawaited(ref.read(themeStoreProvider).write(state.name));
  }
}
