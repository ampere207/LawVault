import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// CLAUDE.md §5: feature and design-system code use only design tokens — no raw `Colors.*` or hex colours.
void main() {
  test('no raw Colors.* or Color(0x…) outside the generated tokens file', () {
    final offenders = <String>[];
    for (final f in Directory(
      'lib',
    ).listSync(recursive: true).whereType<File>()) {
      if (!f.path.endsWith('.dart') || f.path.endsWith('.g.dart')) continue;
      final lines = f.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        final l = lines[i];
        if (RegExp(r'\bColors\.').hasMatch(l) ||
            RegExp(r'\bColor\(0x').hasMatch(l)) {
          offenders.add('${f.path}:${i + 1}: ${l.trim()}');
        }
      }
    }
    expect(offenders, isEmpty);
  });

  test('scope note is present on the About screen (spec §1.3)', () {
    // The text lives in the ARB files (English is the reference); the About section renders it.
    final me = File(
      'lib/features/me/presentation/me_screen.dart',
    ).readAsStringSync();
    expect(me, contains('t.meScopeNote'));
    final en = File('lib/l10n/app_en.arb').readAsStringSync();
    expect(en, contains('cannot by itself prove'));
    expect(en, contains('guarantee legal admissibility'));
  });
}
