import { describe, expect, it } from 'vitest';
import { classify, referencedLocators, type StoredItem } from './orphans';

const NOW = new Date('2026-12-13T00:00:00Z');
const daysAgo = (d: number) => new Date(NOW.getTime() - d * 86_400_000);
const SHA = 'a'.repeat(64);

describe('orphaned storage classification', () => {
  const refs = referencedLocators(
    [
      { backend: 'IPFS', locator: 'bafy-evidence' },
      { backend: 'S3', locator: `sha256/${SHA}/kept.lvenc` },
    ],
    [{ objects: [{ backend: 'IPFS', locator: 'bafy-dossier' }] }, null, { objects: 'bad' }],
  );

  it('never calls anything an evidence row or a dossier names an orphan, however old', () => {
    const out = classify(
      [
        { backend: 'IPFS', locator: 'bafy-evidence', at: daysAgo(400) },
        { backend: 'IPFS', locator: 'bafy-dossier', at: daysAgo(400) },
        { backend: 'S3', locator: `sha256/${SHA}/kept.lvenc`, versionId: 'v1', at: daysAgo(400) },
      ],
      refs,
      new Set(),
      NOW,
      7,
    );
    expect(out.map((o) => o.status)).toEqual(['REFERENCED', 'REFERENCED', 'REFERENCED']);
    expect(out.every((o) => !o.deletableNow)).toBe(true);
  });

  it('a backend mismatch is not a reference (an S3 key equal to a CID string)', () => {
    const [o] = classify(
      [{ backend: 'S3', locator: 'bafy-evidence', at: daysAgo(30) }],
      refs,
      new Set(),
      NOW,
      7,
    );
    expect(o?.status).toBe('ORPHAN');
  });

  it('unreferenced but younger than the minimum age is too new (an upload may still be sealing)', () => {
    const [o] = classify(
      [{ backend: 'IPFS', locator: 'bafy-new', at: daysAgo(2) }],
      refs,
      new Set(),
      NOW,
      7,
    );
    expect(o).toMatchObject({ status: 'TOO_NEW', deletableNow: false });
  });

  it('respects object lock and legal hold', () => {
    const base: StoredItem = { backend: 'S3', locator: 'sha256/x/y.lvenc', at: daysAgo(30) };
    const [locked, expired, held] = classify(
      [
        { ...base, retainUntil: new Date(NOW.getTime() + 86_400_000) },
        { ...base, retainUntil: daysAgo(1) },
        { ...base, legalHold: true },
      ],
      refs,
      new Set(),
      NOW,
      7,
    );
    expect(locked).toMatchObject({ status: 'ORPHAN', deletableNow: false });
    expect(locked?.heldBy).toMatch(/^object lock until 2026-12-14/);
    expect(expired).toMatchObject({ status: 'ORPHAN', deletableNow: true, heldBy: null });
    expect(held).toMatchObject({ status: 'ORPHAN', deletableNow: false, heldBy: 'legal hold' });
  });

  it('says whether the same file was registered under another copy (a retried upload)', () => {
    const other = 'b'.repeat(64);
    const out = classify(
      [
        { backend: 'S3', locator: `sha256/${SHA}/old.lvenc`, at: daysAgo(30) },
        { backend: 'S3', locator: `sha256/${other}/old.lvenc`, at: daysAgo(30) },
        { backend: 'IPFS', locator: 'bafy-x', at: daysAgo(30) },
      ],
      refs,
      new Set([SHA]),
      NOW,
      7,
    );
    expect(out.map((o) => o.sameFileRegistered)).toEqual([true, false, null]);
  });
});
