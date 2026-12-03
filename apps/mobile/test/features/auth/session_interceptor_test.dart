import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lawvault_mobile/features/auth/data/auth_repository.dart';

/// Answers 401 unless the request carries the fresh token; records every request.
class _Adapter implements HttpClientAdapter {
  final seen = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions o,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    seen.add(o);
    final ok = o.headers['Authorization'] == 'Bearer fresh';
    return ResponseBody.fromString(
      jsonEncode(ok ? {'ok': true} : {'code': 'UNAUTHENTICATED'}),
      ok ? 200 : 401,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late Dio dio;
  late _Adapter adapter;
  late String? token;
  late int refreshes;
  late bool refreshSucceeds;

  setUp(() {
    adapter = _Adapter();
    token = 'expired';
    refreshes = 0;
    refreshSucceeds = true;
    dio = Dio()..httpClientAdapter = adapter;
    dio.interceptors.add(
      SessionInterceptor(
        dio: dio,
        accessToken: () => token,
        refresh: () async {
          refreshes++;
          if (refreshSucceeds) token = 'fresh';
          return refreshSucceeds;
        },
      ),
    );
  });

  test('adds a request id, refreshes once on 401 and retries', () async {
    final r = await dio.get<Map<String, dynamic>>('/auth/me');
    expect(r.data, {'ok': true});
    expect(refreshes, 1);
    expect(adapter.seen, hasLength(2));
    expect(
      adapter.seen.first.headers['X-Request-Id'],
      matches(RegExp('^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab]')),
    );
  });

  test('gives up when the refresh fails', () async {
    refreshSucceeds = false;
    await expectLater(dio.get<void>('/auth/me'), throwsA(isA<DioException>()));
    expect(adapter.seen, hasLength(1));
  });

  test('never refreshes for sign-in steps', () async {
    for (final path in ['/auth/login', '/auth/refresh', '/auth/mfa/verify']) {
      await expectLater(dio.post<void>(path), throwsA(isA<DioException>()));
    }
    expect(refreshes, 0);
  });
}
