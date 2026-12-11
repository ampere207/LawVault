import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Every translation carries exactly the English keys and the same placeholders, and is marked as a draft
/// until a native speaker has reviewed it (spec §19.8).
void main() {
  Map<String, dynamic> arb(String locale) =>
      jsonDecode(File('lib/l10n/app_$locale.arb').readAsStringSync())
          as Map<String, dynamic>;

  Iterable<String> messages(Map<String, dynamic> m) =>
      m.keys.where((k) => !k.startsWith('@'));

  Set<String> placeholders(String text) =>
      RegExp(r'\{(\w+)\}').allMatches(text).map((m) => m.group(1)!).toSet();

  final en = arb('en');

  for (final locale in ['hi', 'kn']) {
    test('$locale matches the English keys and placeholders', () {
      final other = arb(locale);
      expect(other['@@locale'], locale);
      expect(messages(other).toSet(), messages(en).toSet());
      for (final key in messages(en)) {
        expect(
          placeholders(other[key] as String),
          placeholders(en[key] as String),
          reason: key,
        );
        expect((other[key] as String).trim(), isNotEmpty, reason: key);
      }
    });

    test('$locale is marked as a draft awaiting native-speaker review', () {
      expect(arb(locale)['@@x-status'], contains('native-speaker review'));
    });
  }
}
