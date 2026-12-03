import 'package:flutter_test/flutter_test.dart';
import 'package:lawvault_mobile/core/design_system/hash_glyph_logic.dart';
import 'package:lawvault_mobile/core/design_system/samples.dart';

// Mirrors apps/web/src/lib/hash-glyph.test.ts — both clients must agree (docs/design-system.md).
void main() {
  test('deterministic, 32 cells, case-insensitive', () {
    final a = glyphCells(sampleHashA);
    expect(a, hasLength(glyphCellCount));
    expect(
      glyphCells(sampleHashA.toUpperCase()).map((c) => c.byte),
      a.map((c) => c.byte),
    );
  });

  test('tone from top 2 bits, intensity from low 6 bits', () {
    final hash =
        '00408'
        '0ff${'0' * 56}';
    final cells = glyphCells(hash);
    expect(cells.take(4).map((c) => c.tone), [
      GlyphTone.brass,
      GlyphTone.fsl,
      GlyphTone.police,
      GlyphTone.court,
    ]);
    expect(cells[0].intensity, closeTo(0.28, 1e-9));
    expect(cells[3].intensity, closeTo(1, 1e-9));
  });

  test('one-byte change is localised to the last cell', () {
    final d = diffCells(sampleHashA, sampleHashB);
    expect(d.where((x) => x), hasLength(1));
    expect(d.last, isTrue);
    expect(
      diffCells(sampleHashA, sampleHashC).where((x) => x).length,
      greaterThan(20),
    );
  });

  test('rejects non-SHA-256 input', () {
    expect(isSha256('abc'), isFalse);
    expect(isSha256(null), isFalse);
    expect(() => glyphCells('zz' * 32), throwsRangeError);
  });

  test('short hash', () => expect(shortHash(sampleHashA), '9f3a…c21e'));
}
