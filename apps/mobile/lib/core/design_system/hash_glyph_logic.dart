// HashGlyph algorithm — must match docs/design-system.md and apps/web/src/lib/hash-glyph.ts exactly.

const int glyphCols = 8;
const int glyphRows = 4;
const int glyphCellCount = glyphCols * glyphRows;

enum GlyphTone { brass, fsl, police, court }

class GlyphCell {
  const GlyphCell({
    required this.index,
    required this.byte,
    required this.tone,
    required this.intensity,
  });

  final int index;
  final int byte;
  final GlyphTone tone;

  /// Fill opacity in [0.28, 1].
  final double intensity;
}

final _sha256Re = RegExp(r'^[0-9a-f]{64}$');

bool isSha256(String? value) =>
    value != null && _sha256Re.hasMatch(value.toLowerCase());

List<GlyphCell> glyphCells(String sha256) {
  final hex = sha256.toLowerCase();
  if (!_sha256Re.hasMatch(hex)) {
    throw RangeError('HashGlyph expects a 64-char hex SHA-256');
  }
  return List.generate(glyphCellCount, (i) {
    final byte = int.parse(hex.substring(i * 2, i * 2 + 2), radix: 16);
    return GlyphCell(
      index: i,
      byte: byte,
      tone: GlyphTone.values[byte >> 6],
      intensity: 0.28 + (0.72 * (byte & 0x3f)) / 63,
    );
  });
}

/// `9f3a…c21e`
String shortHash(String hash, {int head = 4, int tail = 4}) =>
    hash.length <= head + tail
    ? hash
    : '${hash.substring(0, head)}…${hash.substring(hash.length - tail)}';

/// true where the two hashes differ (per cell).
List<bool> diffCells(String a, String b) {
  final ca = glyphCells(a);
  final cb = glyphCells(b);
  return [for (var i = 0; i < glyphCellCount; i++) ca[i].byte != cb[i].byte];
}
