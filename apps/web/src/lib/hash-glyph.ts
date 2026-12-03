// HashGlyph algorithm — must match docs/design-system.md and the Flutter implementation exactly.

export const GLYPH_COLS = 8;
export const GLYPH_ROWS = 4;
export const GLYPH_CELLS = GLYPH_COLS * GLYPH_ROWS;

export const GLYPH_TONES = ['brass', 'fsl', 'police', 'court'] as const;
export type GlyphTone = (typeof GLYPH_TONES)[number];

export interface GlyphCell {
  index: number;
  byte: number;
  tone: GlyphTone;
  /** Fill opacity in [0.28, 1]. */
  intensity: number;
}

const SHA256_RE = /^[0-9a-f]{64}$/;

export function isSha256(value: string | null | undefined): value is string {
  return typeof value === 'string' && SHA256_RE.test(value.toLowerCase());
}

export function glyphCells(sha256: string): GlyphCell[] {
  const hex = sha256.toLowerCase();
  if (!SHA256_RE.test(hex)) throw new RangeError('HashGlyph expects a 64-char hex SHA-256');
  return Array.from({ length: GLYPH_CELLS }, (_, index) => {
    const byte = parseInt(hex.slice(index * 2, index * 2 + 2), 16);
    return {
      index,
      byte,
      tone: GLYPH_TONES[byte >> 6] as GlyphTone,
      intensity: 0.28 + (0.72 * (byte & 0x3f)) / 63,
    };
  });
}

/** `9f3a…c21e` */
export function shortHash(hash: string, head = 4, tail = 4): string {
  return hash.length <= head + tail ? hash : `${hash.slice(0, head)}…${hash.slice(-tail)}`;
}

/** true where the two hashes differ (per cell). */
export function diffCells(a: string, b: string): boolean[] {
  const ca = glyphCells(a);
  const cb = glyphCells(b);
  return ca.map((c, i) => c.byte !== cb[i]?.byte);
}
