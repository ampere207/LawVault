import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lawvault_mobile/core/secure_capture/jcs.dart';

void main() {
  final file = File('../../packages/contracts/test-vectors/jcs.json');
  final vectors = (jsonDecode(file.readAsStringSync()) as Map)['cases'] as List;

  for (final c in vectors.cast<Map<String, Object?>>()) {
    test('JCS vector ${c['id']}', () {
      final out = canonicalize(jsonDecode(c['input']! as String));
      expect(out, c['canonical']);
      if (c['canonicalSha256'] != null) {
        expect(
          sha256.convert(utf8.encode(out)).toString(),
          c['canonicalSha256'],
        );
      }
    });
  }

  test('doubles that are whole numbers drop the fraction, like JavaScript', () {
    expect(
      canonicalize({'a': 8.0, 'b': -0.0, 'c': 12.3052}),
      '{"a":8,"b":0,"c":12.3052}',
    );
  });
}
