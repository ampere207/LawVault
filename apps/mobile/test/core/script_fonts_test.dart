import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lawvault_mobile/core/design_system/tokens/lv_tokens.g.dart';

/// Hindi and Kannada render from bundled fonts (spec §19.2: Noto Sans Devanagari / Kannada fallbacks), so the
/// translated field app looks the same offline and on phones without those system fonts.
void main() {
  const files = {
    'Noto Sans Devanagari': 'NotoSansDevanagari-Variable.ttf',
    'Noto Sans Kannada': 'NotoSansKannada-Variable.ttf',
  };

  test(
    'every script fallback is declared in pubspec with its font and licence',
    () {
      final pubspec = File('pubspec.yaml').readAsStringSync();
      expect(LvFonts.scriptFallback, files.keys.toList());
      for (final MapEntry(key: family, value: file) in files.entries) {
        expect(pubspec, contains('- family: $family'));
        expect(pubspec, contains('- asset: assets/fonts/$file'));
        expect(File('assets/fonts/$file').existsSync(), isTrue, reason: file);
        final licence = 'assets/fonts/OFL-${file.split('-').first}.txt';
        expect(
          File(licence).readAsStringSync(),
          contains('SIL Open Font License'),
          reason: licence,
        );
      }
    },
  );

  test('every type style falls back to the script fonts', () {
    for (final style in [
      LvType.displayXl,
      LvType.title,
      LvType.heading,
      LvType.body,
      LvType.bodyS,
      LvType.caption,
      LvType.mono,
    ]) {
      expect(style.fontFamilyFallback, LvFonts.scriptFallback);
    }
  });

  test('the bundled script fonts load', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    for (final MapEntry(key: family, value: file) in files.entries) {
      final bytes = File('assets/fonts/$file').readAsBytesSync();
      final loader = FontLoader(family)
        ..addFont(
          Future.syncValue(ByteData.sublistView(Uint8List.fromList(bytes))),
        );
      await loader.load();
    }
  });
}
