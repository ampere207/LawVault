import { describe, expect, it } from 'vitest';
import { parseAddedCid } from './ipfs-store';

describe('parseAddedCid (IPFS Cluster /add output)', () => {
  it('takes the last object of newline-delimited output', () => {
    const out = [
      JSON.stringify({ name: 'part', cid: 'bafkreiaaaa', size: 10 }),
      JSON.stringify({ name: 'evidence.lvenc', cid: 'bafybeiroot', size: 20, allocations: [] }),
      '',
    ].join('\n');
    expect(parseAddedCid(out)).toBe('bafybeiroot');
  });

  it('accepts a JSON array and the {"/": cid} link form', () => {
    expect(parseAddedCid(JSON.stringify([{ cid: { '/': 'bafyarray' } }]))).toBe('bafyarray');
  });

  it('returns null when no CID is present', () => {
    expect(parseAddedCid(JSON.stringify({ name: 'x' }))).toBeNull();
  });
});
