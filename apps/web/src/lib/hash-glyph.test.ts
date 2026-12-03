import { describe, expect, it } from 'vitest';
import { GLYPH_CELLS, diffCells, glyphCells, isSha256, shortHash } from './hash-glyph';
import { SAMPLE_HASH_A, SAMPLE_HASH_B, SAMPLE_HASH_C } from './fixtures';

describe('HashGlyph algorithm (docs/design-system.md)', () => {
  it('is deterministic and produces 32 cells', () => {
    const a = glyphCells(SAMPLE_HASH_A);
    expect(a).toHaveLength(GLYPH_CELLS);
    expect(glyphCells(SAMPLE_HASH_A.toUpperCase())).toEqual(a);
  });

  it('maps byte → tone (top 2 bits) and intensity (low 6 bits)', () => {
    const hash = '00' + '40' + '80' + 'ff' + '0'.repeat(56);
    const [c0, c1, c2, c3] = glyphCells(hash);
    expect([c0?.tone, c1?.tone, c2?.tone, c3?.tone]).toEqual(['brass', 'fsl', 'police', 'court']);
    expect(c0?.intensity).toBeCloseTo(0.28);
    expect(c3?.intensity).toBeCloseTo(1);
  });

  it('different hashes look different; one-byte change is localised', () => {
    expect(diffCells(SAMPLE_HASH_A, SAMPLE_HASH_C).filter(Boolean).length).toBeGreaterThan(20);
    const d = diffCells(SAMPLE_HASH_A, SAMPLE_HASH_B);
    expect(d.filter(Boolean)).toHaveLength(1);
    expect(d[31]).toBe(true);
  });

  it('rejects anything that is not a SHA-256', () => {
    expect(isSha256('abc')).toBe(false);
    expect(isSha256(null)).toBe(false);
    expect(() => glyphCells('zz'.repeat(32))).toThrow(RangeError);
  });

  it('shortens as 4…4', () => {
    expect(shortHash(SAMPLE_HASH_A)).toBe('9f3a…c21e');
  });
});
