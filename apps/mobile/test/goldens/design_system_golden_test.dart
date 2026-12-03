@Tags(['golden'])
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lawvault_mobile/core/design_system/components/custody_chain.dart';
import 'package:lawvault_mobile/core/design_system/components/evidence_card.dart';
import 'package:lawvault_mobile/core/design_system/lv_theme.dart';
import 'package:lawvault_mobile/core/design_system/samples.dart';
import 'package:lawvault_mobile/features/dev_gallery/presentation/gallery_screen.dart';
import 'package:material_ui/material_ui.dart';

// Goldens are generated and compared on Windows (ADR-002): `make mobile-goldens`.

const phone = Size(390, 844);
const tablet = Size(834, 1194);

/// Full-screen golden (gallery) at a device size.
Future<void> _screen(
  WidgetTester t,
  String name,
  Widget child, {
  required Size size,
}) async {
  for (final b in Brightness.values) {
    t.view.physicalSize = size * 2;
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    await t.pumpWidget(_app(b, Scaffold(body: child)));
    await t.pump(const Duration(milliseconds: 50));
    await expectLater(
      find.byType(Scaffold),
      matchesGoldenFile('goldens/${name}_${b.name}.png'),
    );
  }
}

/// Component golden: phone width, height fitted to the content.
Future<void> _component(WidgetTester t, String name, Widget child) async {
  const key = ValueKey('golden');
  for (final b in Brightness.values) {
    t.view.physicalSize = const Size(390, 2400) * 2;
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      _app(
        b,
        Builder(
          builder: (context) => Align(
            alignment: Alignment.topLeft,
            child: RepaintBoundary(
              key: key,
              child: ColoredBox(
                color: context.lv.bgBase,
                child: SizedBox(
                  width: 390,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: child,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await t.pump(const Duration(milliseconds: 50));
    await expectLater(
      find.byKey(key),
      matchesGoldenFile('goldens/${name}_${b.name}.png'),
    );
  }
}

Widget _app(Brightness b, Widget home) => ProviderScope(
  child: MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: buildLvTheme(b),
    themeAnimationDuration: Duration.zero,
    builder: (context, w) => MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: true),
      child: w!,
    ),
    home: Material(type: MaterialType.transparency, child: home),
  ),
);

void main() {
  testWidgets(
    'HashGlyph',
    (t) => _component(t, 'hash_glyph', const HashGlyphDemo()),
  );
  testWidgets(
    'IntegritySeal',
    (t) => _component(t, 'integrity_seal', const SealDemo()),
  );
  testWidgets(
    'TimeClaimChip',
    (t) => _component(t, 'time_claim_chip', const TimeChipDemo()),
  );
  testWidgets('Badges', (t) => _component(t, 'badges', const BadgeDemo()));
  testWidgets(
    'EvidenceCard',
    (t) => _component(
      t,
      'evidence_card',
      Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 12,
        children: [
          EvidenceCard(evidence: sampleEvidence[0]),
          for (final e in sampleEvidence)
            EvidenceCard(evidence: e, variant: EvidenceCardVariant.list),
        ],
      ),
    ),
  );
  testWidgets(
    'CustodyChain',
    (t) => _component(t, 'custody_chain', CustodyChain(items: sampleCustody)),
  );
  testWidgets(
    'Gallery phone',
    (t) => _screen(t, 'gallery_phone', const GalleryBody(), size: phone),
  );
  testWidgets(
    'Gallery tablet',
    (t) => _screen(t, 'gallery_tablet', const GalleryBody(), size: tablet),
  );
}
