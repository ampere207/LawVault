import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lawvault_api/lawvault_api.dart';
import 'package:lawvault_mobile/core/design_system/lv_theme.dart';
import 'package:lawvault_mobile/features/auth/application/auth_controller.dart';
import 'package:lawvault_mobile/features/auth/data/auth_repository.dart';
import 'package:lawvault_mobile/features/auth/data/token_store.dart';
import 'package:lawvault_mobile/features/auth/presentation/sign_in_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fake_auth.dart';

void main() {
  late FakeAuthRepository repo;
  late MemoryRefreshTokenStore store;
  late ProviderContainer container;

  Future<void> pumpScreen(WidgetTester t) async {
    t.view.physicalSize = const Size(1170, 2532);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    container = ProviderContainer(overrides: authOverrides(repo, store));
    addTearDown(container.dispose);
    await t.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: buildLvTheme(Brightness.dark),
          home: const SignInScreen(),
        ),
      ),
    );
  }

  Future<void> enterCredentials(WidgetTester t) async {
    await t.enterText(find.byKey(const ValueKey('username')), 'ravi.field');
    await t.enterText(find.byKey(const ValueKey('password')), 'secret pass');
    await t.tap(find.text('Continue'));
    await t.pumpAndSettle();
  }

  setUp(() {
    repo = FakeAuthRepository();
    store = MemoryRefreshTokenStore();
  });

  testWidgets('password then TOTP signs in', (t) async {
    await pumpScreen(t);
    await enterCredentials(t);
    expect(
      find.text('Enter the 6-digit code from your authenticator app.'),
      findsOneWidget,
    );
    await t.enterText(find.byKey(const ValueKey('otp')), '123456');
    await t.tap(find.text('Sign in').last);
    await t.pumpAndSettle();
    expect(repo.calls, ['login ravi.field', 'verify mfa-1 123456']);
    expect(container.read(authControllerProvider).status, AuthStatus.signedIn);
    expect(store.token, 'refresh-1');
  });

  testWidgets('first sign-in shows the key to add to an authenticator', (
    t,
  ) async {
    repo.stage = LoginResponseStageEnum.MFA_ENROLL;
    await pumpScreen(t);
    await enterCredentials(t);
    expect(find.text('Set up two-step verification'), findsOneWidget);
    expect(find.text('JBSWY3DPEHPK3PXP'), findsOneWidget);
    expect(find.text('Finish setup'), findsOneWidget);
  });

  testWidgets('wrong password is explained and nothing is signed in', (
    t,
  ) async {
    repo.loginError = const AuthFailure(
      'INVALID_CREDENTIALS',
      'That username and password don’t match.',
    );
    await pumpScreen(t);
    await enterCredentials(t);
    expect(find.textContaining('don’t match'), findsOneWidget);
    expect(
      container.read(authControllerProvider).status,
      isNot(AuthStatus.signedIn),
    );
  });

  testWidgets('expired MFA step goes back to the password', (t) async {
    repo.verifyError = const AuthFailure('MFA_TOKEN_INVALID', 'Expired.');
    await pumpScreen(t);
    await enterCredentials(t);
    await t.enterText(find.byKey(const ValueKey('otp')), '123456');
    await t.tap(find.text('Sign in').last);
    await t.pumpAndSettle();
    expect(find.textContaining('sign-in step expired'), findsOneWidget);
    expect(find.byKey(const ValueKey('password')), findsOneWidget);
  });

  testWidgets('validates before calling the API', (t) async {
    await pumpScreen(t);
    await t.tap(find.text('Continue'));
    await t.pump();
    expect(find.text('Enter your username'), findsOneWidget);
    expect(repo.calls, isEmpty);
  });
}
