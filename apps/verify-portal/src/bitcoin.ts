import {
  bitcoinAttestations,
  checkBitcoinAttestation,
  hashesEqual,
  parseOtsFile,
} from '@lawvault/lv-crypto-ts';

/**
 * Public Bitcoin block explorers (Esplora API). Neither is LawVault: the header the proof is checked against comes
 * from outside the consortium. The second is asked only when the first does not answer.
 */
export const BITCOIN_APIS = ['https://blockstream.info/api', 'https://mempool.space/api'];

export type OtsOutcome =
  /** The receipt folds to the Merkle root of block `height`, whose header came from `source`. */
  | { state: 'bitcoin'; height: number; time: Date; blockHash: string; source: string }
  /** Only a calendar's promise so far: the commitment is not in a Bitcoin block yet. */
  | { state: 'calendar-only' }
  /** The receipt or the header disagrees with this batch: do not rely on it. */
  | { state: 'mismatch'; detail: string }
  /** No Bitcoin explorer answered: nothing was decided. */
  | { state: 'unreachable' };

async function text(url: string) {
  const res = await fetch(url, { credentials: 'omit', signal: AbortSignal.timeout(15_000) });
  if (!res.ok) throw new Error(`HTTP ${res.status}`);
  return (await res.text()).trim();
}

/** Height → block hash and 80-byte header, from the first explorer that answers. */
async function header(height: number, fetchText = text) {
  for (const base of BITCOIN_APIS) {
    try {
      const hash = await fetchText(`${base}/block-height/${height}`);
      if (!/^[0-9a-f]{64}$/.test(hash)) continue;
      const hdr = await fetchText(`${base}/block/${hash}/header`);
      if (!/^[0-9a-f]{160}$/.test(hdr)) continue;
      return { hash, header: hdr, source: new URL(base).host };
    } catch {
      // try the next explorer
    }
  }
  return null;
}

/**
 * Checks a batch's `.ots` file: it must commit to the batch root, and its Bitcoin attestation must fold to the
 * Merkle root in the block header (which must also hash to the block the explorer named).
 */
export async function checkOts(
  ots: Uint8Array,
  batchRoot: string,
  fetchText: (url: string) => Promise<string> = text,
): Promise<OtsOutcome> {
  let parsed;
  try {
    parsed = await parseOtsFile(ots);
  } catch (e) {
    return {
      state: 'mismatch',
      detail: `The receipt could not be read (${(e as Error).message}).`,
    };
  }
  const digest = [...parsed.digest].map((b) => b.toString(16).padStart(2, '0')).join('');
  if (!hashesEqual(digest, batchRoot))
    return { state: 'mismatch', detail: 'The receipt is for a different root than this batch.' };
  const att = bitcoinAttestations(parsed.timestamp)[0];
  if (!att) return { state: 'calendar-only' };
  const h = await header(att.height, fetchText);
  if (!h) return { state: 'unreachable' };
  const c = await checkBitcoinAttestation(att.msg, h.header);
  if (c.blockHash !== h.hash)
    return {
      state: 'mismatch',
      detail: `The header from ${h.source} does not hash to the block it named.`,
    };
  if (!c.matches)
    return {
      state: 'mismatch',
      detail: `The receipt does not lead to the Merkle root of Bitcoin block ${att.height}.`,
    };
  return {
    state: 'bitcoin',
    height: att.height,
    time: c.time,
    blockHash: h.hash,
    source: h.source,
  };
}

/** The batch's `.ots` file from LawVault (public, no login). */
export async function fetchOtsFile(batchId: number): Promise<Uint8Array> {
  const res = await fetch(`/api/v1/public/anchors/${batchId}/ots`, { credentials: 'omit' });
  if (!res.ok) throw new Error(`HTTP ${res.status}`);
  return new Uint8Array(await res.arrayBuffer());
}
