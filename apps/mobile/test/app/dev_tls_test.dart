import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lawvault_mobile/app/dev_tls.dart';

void main() {
  // flutter_test installs its own HttpOverrides; keep it and put it back after each test.
  late HttpOverrides? before;
  setUp(() => before = HttpOverrides.current);
  tearDown(() => HttpOverrides.global = before);

  test('no dev CA given: nothing is overridden', () {
    expect(trustDevCa(''), isFalse);
    expect(HttpOverrides.current, same(before));
  });

  test('a dev CA is added for this isolate and HTTP clients still build', () {
    // A test-only CA certificate (the dev TSA's), standing in for the dev TLS root.
    final pem = File('test/app/dev_ca_fixture.pem').readAsBytesSync();
    expect(trustDevCa(base64.encode(pem)), isTrue);
    expect(HttpOverrides.current, isA<DevCaHttpOverrides>());
    final client = HttpClient();
    addTearDown(client.close);
  });

  test('a malformed CA fails loudly instead of being ignored', () {
    expect(trustDevCa(base64.encode(utf8.encode('not a certificate'))), isTrue);
    expect(HttpClient.new, throwsA(isA<TlsException>()));
  });
}
