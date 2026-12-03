import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lawvault_mobile/app/app.dart';
import 'package:lawvault_mobile/app/config.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _boot(WidgetTester t, Flavor flavor) async {
  t.view.physicalSize = const Size(1170, 2532);
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    ProviderScope(
      overrides: [
        appConfigProvider.overrideWithValue(AppConfig(flavor: flavor)),
      ],
      child: const LawVaultApp(),
    ),
  );
  // Splash → Tasks.
  expect(find.text('Evidence, sealed at the source.'), findsOneWidget);
  await t.pump(const Duration(milliseconds: 1800));
  await t.pump(const Duration(milliseconds: 400));
}

void main() {
  testWidgets('splash opens the tab shell with five destinations', (t) async {
    await _boot(t, Flavor.dev);
    expect(find.text('No tasks assigned'), findsOneWidget);
    for (final key in ['tasks', 'map', 'capture', 'queue', 'me']) {
      expect(find.byKey(ValueKey('nav-$key')), findsOneWidget);
    }
    expect(find.bySemanticsLabel('Capture evidence'), findsOneWidget);
  });

  testWidgets('centre Capture button opens the capture tab', (t) async {
    await _boot(t, Flavor.dev);
    await t.tap(find.byKey(const ValueKey('nav-capture')));
    await t.pump(const Duration(milliseconds: 300));
    expect(find.text('Secure capture arrives in P1.6'), findsOneWidget);
  });

  testWidgets('dev build exposes /dev/gallery from Me', (t) async {
    await _boot(t, Flavor.dev);
    await t.tap(find.byKey(const ValueKey('nav-me')));
    await t.pump(const Duration(milliseconds: 300));
    await t.ensureVisible(find.text('Design system gallery'));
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
}
