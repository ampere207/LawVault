import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lawvault_api/lawvault_api.dart';
import 'package:lawvault_mobile/app/app.dart';
import 'package:lawvault_mobile/app/config.dart';
import 'package:lawvault_mobile/features/auth/data/token_store.dart';
import 'package:lawvault_mobile/features/queue/application/queue_providers.dart';
import 'package:lawvault_mobile/features/queue/data/queue_db.dart';
import 'package:lawvault_mobile/features/tasks/presentation/tasks_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fake_auth.dart';

/// Boots the app. With [signedIn] a refresh token is already stored, so the splash restores the session.
Future<FakeAuthRepository> _boot(
  WidgetTester t,
  Flavor flavor, {
  bool signedIn = true,
}) async {
  final repo = FakeAuthRepository();
  final store = MemoryRefreshTokenStore(signedIn ? 'refresh-0' : null);
  t.view.physicalSize = const Size(1170, 2532);
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    ProviderScope(
      overrides: [
        appConfigProvider.overrideWithValue(
          AppConfig(flavor: flavor, apiBaseUrl: 'http://test.invalid/api/v1'),
        ),
        ...authOverrides(repo, store),
        custodyInboxProvider.overrideWith(
          (ref) async => CustodyInbox(incoming: const [], holding: const []),
        ),
        captureCasesProvider.overrideWith(
          (ref) async => (cases: const <CachedCase>[], offline: false),
        ),
        queueItemsProvider.overrideWith(
          (ref) => Stream.value(const <Capture>[]),
        ),
        syncControllerProvider.overrideWith(_IdleSync.new),
      ],
      child: const LawVaultApp(),
    ),
  );
  // Splash → Tasks (or sign-in).
  expect(find.text('Evidence, sealed at the source.'), findsOneWidget);
  await t.pump(const Duration(milliseconds: 1800));
  await t.pump(const Duration(milliseconds: 400));
  return repo;
}

/// No connectivity listener or timers in widget tests.
class _IdleSync extends SyncController {
  @override
  SyncStatus build() =>
      (online: true, syncing: false, lastSync: null, lastError: null);
}

void main() {
  testWidgets('splash opens the tab shell with five destinations', (t) async {
    await _boot(t, Flavor.dev);
    expect(find.text('Nothing waiting for you'), findsOneWidget);
    for (final key in ['tasks', 'map', 'capture', 'queue', 'me']) {
      expect(find.byKey(ValueKey('nav-$key')), findsOneWidget);
    }
    expect(find.bySemanticsLabel('Capture evidence'), findsOneWidget);
  });

  testWidgets('centre Capture button opens the capture tab', (t) async {
    await _boot(t, Flavor.dev);
    await t.tap(find.byKey(const ValueKey('nav-capture')));
    await t.pump(const Duration(milliseconds: 300));
    await t.pump();
    await t.pump(const Duration(milliseconds: 100));
    expect(find.text('No open cases'), findsOneWidget);
  });

  testWidgets('dev build exposes /dev/gallery from Me', (t) async {
    await _boot(t, Flavor.dev);
    await t.tap(find.byKey(const ValueKey('nav-me')));
    await t.pump(const Duration(milliseconds: 300));
    await t.scrollUntilVisible(find.text('Design system gallery'), 200);
    await t.pump();
    await t.tap(find.text('Design system gallery'));
    for (var i = 0; i < 10; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Design system'), findsOneWidget);
    expect(find.text('Colours'), findsOneWidget);
    expect(find.text('HashGlyph'), findsOneWidget);
  });

  testWidgets('prod build hides the dev gallery', (t) async {
    await _boot(t, Flavor.prod);
    await t.tap(find.byKey(const ValueKey('nav-me')));
    await t.pump(const Duration(milliseconds: 300));
    await t.scrollUntilVisible(
      find.textContaining('guarantee legal admissibility'),
      200,
    );
    expect(find.text('Design system gallery'), findsNothing);
    expect(
      find.textContaining('guarantee legal admissibility'),
      findsOneWidget,
    );
  });

  testWidgets('theme switch flips to Paper Record', (t) async {
    await _boot(t, Flavor.dev);
    await t.tap(find.byKey(const ValueKey('nav-me')));
    await t.pump(const Duration(milliseconds: 300));
    expect(find.text('Midnight Ledger'), findsOneWidget);
    await t.tap(find.text('Dark theme'));
    await t.pump(const Duration(milliseconds: 300));
    expect(find.text('Paper Record (light)'), findsOneWidget);
  });

  testWidgets(
    'English by default; Kannada (draft) chosen on Me relabels the app',
    (t) async {
      await _boot(t, Flavor.dev);
      expect(find.text('Queue'), findsOneWidget);
      await t.tap(find.byKey(const ValueKey('nav-me')));
      await t.pump(const Duration(milliseconds: 300));
      await t.ensureVisible(find.byKey(const ValueKey('lang-kn')));
      await t.pump();
      await t.tap(find.byKey(const ValueKey('lang-kn')));
      await t.pump(const Duration(milliseconds: 300));
      expect(find.text('ಸರದಿ'), findsOneWidget); // Queue tab
      expect(find.text('ಭಾಷೆ'), findsOneWidget); // Language section
      expect(find.bySemanticsLabel('ಸಾಕ್ಷ್ಯ ದಾಖಲಿಸಿ'), findsOneWidget);
      await t.ensureVisible(find.byKey(const ValueKey('lang-en')));
      await t.pump();
      await t.tap(find.byKey(const ValueKey('lang-en')));
      await t.pump(const Duration(milliseconds: 300));
      expect(find.text('Queue'), findsOneWidget);
    },
  );

  testWidgets('without a session the splash opens sign-in', (t) async {
    await _boot(t, Flavor.dev, signedIn: false);
    expect(find.text('Sign in'), findsOneWidget);
    expect(find.byKey(const ValueKey('nav-tasks')), findsNothing);
  });

  testWidgets('Me shows the signed-in user and signs out to sign-in', (
    t,
  ) async {
    final repo = await _boot(t, Flavor.dev);
    await t.tap(find.byKey(const ValueKey('nav-me')));
    await t.pump(const Duration(milliseconds: 300));
    expect(find.text('Ravi Kumar'), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('sign-out')));
    for (var i = 0; i < 5; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    expect(repo.calls, contains('logout'));
    expect(find.text('Sign in'), findsOneWidget);
  });
}
