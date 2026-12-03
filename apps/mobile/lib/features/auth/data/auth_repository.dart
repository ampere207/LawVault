import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lawvault_api/lawvault_api.dart';
import 'package:lawvault_mobile/app/config.dart';

/// A failed auth call, with the API's stable error code and a plain-language message (spec §19.8).
class AuthFailure implements Exception {
  const AuthFailure(this.code, this.message);

  factory AuthFailure.from(Object error) {
    if (error is AuthFailure) return error;
    if (error is DioException) {
      final data = error.response?.data;
      if (data is Map && data['code'] is String) {
        final code = data['code'] as String;
        return AuthFailure(
          code,
          _messages[code] ??
              ((error.response?.statusCode ?? 0) >= 500
                  ? 'The server had a problem. Try again in a moment.'
                  : 'The request failed. Try again.'),
        );
      }
      if (error.response == null) {
        return const AuthFailure(
          'OFFLINE',
          'Can’t reach the server. Check your connection and try again.',
        );
      }
    }
    return const AuthFailure('UNKNOWN', 'Something went wrong. Try again.');
  }

  final String code;
  final String message;

  /// The password step has to be repeated.
  bool get restartsSignIn =>
      code == 'MFA_TOKEN_INVALID' || code == 'MFA_NOT_ENROLLED';

  static const _messages = <String, String>{
    'INVALID_CREDENTIALS':
        'That username and password don’t match. Check both and try again.',
    'ACCOUNT_LOCKED':
        'This account is locked after too many failed attempts. Try again later or ask an administrator.',
    'ACCOUNT_INACTIVE':
        'This account is suspended. Ask your administrator to reactivate it.',
    'RATE_LIMITED': 'Too many attempts. Wait a minute, then try again.',
    'MFA_TOKEN_INVALID':
        'Your sign-in step expired. Enter your username and password again.',
    'MFA_INVALID':
        'That code didn’t match. Check your authenticator app and enter the current 6-digit code.',
    'MFA_NOT_ENROLLED':
        'Two-step verification isn’t set up for this account yet. Sign in again to set it up.',
    'MFA_ALREADY_ENROLLED':
        'Two-step verification is already set up. Enter the code from your authenticator app.',
  };

  @override
  String toString() => 'AuthFailure($code)';
}

abstract interface class AuthRepository {
  Future<LoginResponse> login(String username, String password);
  Future<MfaEnrollResponse> enroll(String mfaToken);
  Future<TokenResponse> verify(String mfaToken, String code);
  Future<TokenResponse> refresh(String refreshToken);
  Future<void> logout();
}

/// Talks to the API through the generated client. Every error surfaces as an [AuthFailure].
class ApiAuthRepository implements AuthRepository {
  ApiAuthRepository(this._api);

  final AuthApi _api;

  Future<T> _call<T>(Future<Response<T>> Function() f) async {
    try {
      final r = await f();
      return r.data as T;
    } on Object catch (e) {
      throw AuthFailure.from(e);
    }
  }

  @override
  Future<LoginResponse> login(String username, String password) => _call(
    () => _api.authLogin(
      loginRequest: LoginRequest(username: username, password: password),
    ),
  );

  @override
  Future<MfaEnrollResponse> enroll(String mfaToken) => _call(
    () => _api.authMfaEnroll(
      mfaEnrollRequest: MfaEnrollRequest(mfaToken: mfaToken),
    ),
  );

  @override
  Future<TokenResponse> verify(String mfaToken, String code) => _call(
    () => _api.authMfaVerify(
      mfaVerifyRequest: MfaVerifyRequest(mfaToken: mfaToken, code: code),
    ),
  );

  @override
  Future<TokenResponse> refresh(String refreshToken) => _call(
    () => _api.authRefresh(
      refreshRequest: RefreshRequest(refreshToken: refreshToken),
    ),
  );

  @override
  Future<void> logout() => _call(_api.authLogout);
}

/// Paths where a 401 means "wrong credentials", never "refresh and retry".
final _signInPath = RegExp('/auth/(login|refresh|mfa/)');

/// Adds the request id and bearer token; on a 401 refreshes once (single-flight) and retries the request.
class SessionInterceptor extends Interceptor {
  SessionInterceptor({
    required this.dio,
    required this.accessToken,
    required this.refresh,
  });

  final Dio dio;
  final String? Function() accessToken;
  final Future<bool> Function() refresh;
  static const _retried = 'lv.retried';
  static final _rng = Random.secure();

  static String requestId() {
    final b = List<int>.generate(16, (_) => _rng.nextInt(256));
    b[6] = (b[6] & 0x0f) | 0x40;
    b[8] = (b[8] & 0x3f) | 0x80;
    final h = b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();
    return '${h.substring(0, 8)}-${h.substring(8, 12)}-${h.substring(12, 16)}-'
        '${h.substring(16, 20)}-${h.substring(20)}';
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.headers['X-Request-Id'] = requestId();
    final token = accessToken();
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    } else {
      options.headers.remove('Authorization');
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final o = err.requestOptions;
    if (err.response?.statusCode != 401 ||
        o.extra[_retried] == true ||
        _signInPath.hasMatch(o.path)) {
      return handler.next(err);
    }
    if (!await refresh()) return handler.next(err);
    try {
      o.extra[_retried] = true;
      handler.resolve(await dio.fetch<dynamic>(o));
    } on DioException catch (e) {
      handler.next(e);
    }
  }
}

/// Session hooks the interceptor needs; overridden by the auth controller (avoids a provider cycle).
class SessionHooks {
  String? Function() accessToken = () => null;
  Future<bool> Function() refresh = () async => false;
}

final sessionHooksProvider = Provider<SessionHooks>((ref) => SessionHooks());

final apiProvider = Provider<LawvaultApi>((ref) {
  final config = ref.watch(appConfigProvider);
  final hooks = ref.watch(sessionHooksProvider);
  final dio = Dio(
    BaseOptions(
      baseUrl: config.apiBaseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 20),
      // The API returns the refresh token in the body (not a cookie) for mobile clients.
      headers: {'X-Client': 'mobile'},
    ),
  );
  dio.interceptors.add(
    SessionInterceptor(
      dio: dio,
      accessToken: () => hooks.accessToken(),
      refresh: () => hooks.refresh(),
    ),
  );
  return LawvaultApi(dio: dio, interceptors: const []);
});

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => ApiAuthRepository(ref.watch(apiProvider).getAuthApi()),
);
