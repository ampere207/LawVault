import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lawvault_mobile/app/router.dart';
import 'package:lawvault_mobile/features/auth/application/auth_controller.dart';
import 'package:lawvault_mobile/features/auth/data/auth_repository.dart';
import 'package:lawvault_mobile/features/auth/data/token_store.dart';

import '../../support/fake_auth.dart';

void main() {
  late FakeAuthRepository repo;
  late MemoryRefreshTokenStore store;
  late ProviderContainer c;

  ProviderContainer make() {
    final container = ProviderContainer(overrides: authOverrides(repo, store));
    addTearDown(container.dispose);
    return container;
  }

  setUp(() {
    repo = FakeAuthRepository();
    store = MemoryRefreshTokenStore();
  });

  test('without a stored refresh token the user is signed out', () async {
    c = make();
    expect(
      await c.read(authControllerProvider.notifier).restore(),
      AuthStatus.signedOut,
    );
    expect(repo.calls, isEmpty);
  });

  test('restores and rotates the stored refresh token', () async {
    store.token = 'refresh-0';
    c = make();
    expect(
      await c.read(authControllerProvider.notifier).restore(),
      AuthStatus.signedIn,
    );
    expect(repo.calls, ['refresh refresh-0']);
    expect(store.token, 'refresh-2');
    expect(c.read(authControllerProvider).accessToken, 'access-2');
  });

  test('a rejected refresh clears the stored token', () async {
    store.token = 'refresh-0';
    repo.refreshError = const AuthFailure('REFRESH_REUSED', '');
    c = make();
    await c.read(authControllerProvider.notifier).restore();
    expect(c.read(authControllerProvider).status, AuthStatus.signedOut);
    expect(store.token, isNull);
  });

  test('offline at launch keeps the stored token for a later retry', () async {
    store.token = 'refresh-0';
    repo.refreshError = const AuthFailure('OFFLINE', '');
    c = make();
    await c.read(authControllerProvider.notifier).restore();
    expect(c.read(authControllerProvider).status, AuthStatus.signedOut);
    expect(store.token, 'refresh-0');
  });

  test('refresh is single-flight', () async {
    store.token = 'refresh-0';
    c = make();
    final auth = c.read(authControllerProvider.notifier);
    final results = await Future.wait([
      auth.refresh(),
      auth.refresh(),
      auth.refresh(),
    ]);
    expect(results, [true, true, true]);
    expect(repo.refreshCount, 1);
  });

  test('verify stores the refresh token; sign-out clears it', () async {
    c = make();
    final auth = c.read(authControllerProvider.notifier);
    await auth.verify('mfa-1', '123456');
    expect(c.read(authControllerProvider).user?.username, 'ravi.field');
    expect(store.token, 'refresh-1');
    expect(await auth.signOut(), isTrue);
    expect(store.token, isNull);
    expect(c.read(authControllerProvider).status, AuthStatus.signedOut);
  });

  test('maps API problems to plain-language failures', () {
    final f = AuthFailure.from(
      DioException(
        requestOptions: RequestOptions(path: '/auth/login'),
        response: Response(
          requestOptions: RequestOptions(path: '/auth/login'),
          statusCode: 401,
          data: {'code': 'INVALID_CREDENTIALS'},
        ),
      ),
    );
    expect(f.code, 'INVALID_CREDENTIALS');
    expect(f.message, contains('don’t match'));
    expect(
      AuthFailure.from(
        DioException(requestOptions: RequestOptions(path: '/x')),
      ).code,
      'OFFLINE',
    );
  });

  test('route guard', () {
    expect(authRedirect(Routes.tasks, AuthStatus.signedOut), Routes.signIn);
    expect(authRedirect(Routes.tasks, AuthStatus.unknown), Routes.signIn);
    expect(authRedirect(Routes.tasks, AuthStatus.signedIn), isNull);
    expect(authRedirect(Routes.signIn, AuthStatus.signedIn), Routes.tasks);
    expect(authRedirect(Routes.signIn, AuthStatus.signedOut), isNull);
    expect(authRedirect(Routes.splash, AuthStatus.signedOut), isNull);
  });
}
