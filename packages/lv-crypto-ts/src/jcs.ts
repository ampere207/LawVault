import canonicalizeImpl from 'canonicalize';

/**
 * RFC 8785 JSON Canonicalization Scheme. Use for anything that is hashed or signed (CLAUDE.md §4).
 * Throws on values JSON cannot represent (undefined at top level, NaN/Infinity, BigInt).
 */
export function canonicalize(value: unknown): string {
  if (typeof value === 'number' && !Number.isFinite(value))
    throw new TypeError('JCS: non-finite number');
  const out = (canonicalizeImpl as (v: unknown) => string | undefined)(value);
  if (out === undefined) throw new TypeError('JCS: value is not representable as JSON');
  return out;
}

/** UTF-8 bytes of the canonical form. */
export function canonicalBytes(value: unknown): Uint8Array {
  return new TextEncoder().encode(canonicalize(value));
}
