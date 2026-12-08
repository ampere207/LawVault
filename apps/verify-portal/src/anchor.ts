import { anchorLeaf, hashesEqual, verifyMerkleProof } from '@lawvault/lv-crypto-ts';
import type { PublicAnchorProof } from './api';
import { h, result } from './dom';

/** Public Amoy RPC used for the on-chain read; it is a different party from LawVault. */
const AMOY_RPC =
  (import.meta.env['VITE_AMOY_RPC_URL'] as string | undefined) ??
  'https://polygon-amoy-bor-rpc.publicnode.com';
const AMOY_CHAIN_ID = '0x13882'; // 80002
/** keccak256("roots(uint64)")[0..4] */
const ROOTS_SELECTOR = '0x1e3f0320';
const EXPLORER = 'https://amoy.polygonscan.com';

async function rpc(method: string, params: unknown[]): Promise<string> {
  const res = await fetch(AMOY_RPC, {
    method: 'POST',
    headers: { 'content-type': 'application/json' },
    credentials: 'omit',
    body: JSON.stringify({ jsonrpc: '2.0', id: 1, method, params }),
  });
  const body = (await res.json()) as { result?: string; error?: { message?: string } };
  if (!res.ok || typeof body.result !== 'string') throw new Error(body.error?.message ?? 'rpc');
  return body.result;
}

/** roots[batchId] read straight from LawVaultAnchor on Amoy, lowercase hex without 0x (null = empty). */
async function rootOnChain(contract: string, batchId: number): Promise<string | null> {
  if ((await rpc('eth_chainId', [])).toLowerCase() !== AMOY_CHAIN_ID)
    throw new Error('wrong chain');
  const data = ROOTS_SELECTOR + batchId.toString(16).padStart(64, '0');
  const out = (await rpc('eth_call', [{ to: contract, data }, 'latest'])).toLowerCase();
  const hex = out.replace(/^0x/, '');
  return /^0{64}$/.test(hex) ? null : hex;
}

/** One-line state for the facts list. */
export function anchorSummary(p: PublicAnchorProof | null): string {
  if (!p) return 'Not anchored yet';
  if (p.network === 'NOOP') return `Batch ${p.batchId} built, not published (development mode)`;
  if (p.status === 'FAILED')
    return `Batch ${p.batchId}: publishing failed, LawVault staff notified`;
  if (p.network === 'OTS')
    return `Batch ${p.batchId}: OpenTimestamps calendar receipt (Bitcoin attestation pending)`;
  if (p.status === 'PENDING' || p.status === 'SUBMITTED')
    return `Batch ${p.batchId}: sent to Polygon Amoy, waiting for confirmations`;
  return `Batch ${p.batchId} on Polygon Amoy (testnet)`;
}

/**
 * "Verify on public chain" (spec §15.4): recompute the leaf from its fields, check that it names the registered
 * hash, fold the Merkle proof, and compare with roots[batchId] read from a public Amoy RPC, not from LawVault.
 */
export function anchorCard(p: PublicAnchorProof | null, registeredSha256: string) {
  if (!p || p.network === 'NOOP' || p.status === 'FAILED') return null;
  const out = h('div', { 'aria-live': 'polite' });
  const button = h('button', { type: 'button' }, 'Verify on public chain') as HTMLButtonElement;
  const line = (ok: boolean, text: string) => h('li', {}, `${ok ? '✓' : '✗'} ${text}`);

  button.addEventListener('click', () => {
    button.disabled = true;
    out.replaceChildren(h('p', {}, 'Checking the proof…'));
    void (async () => {
      const leaf = await anchorLeaf(p.fields);
      const leafOk = hashesEqual(leaf, p.leaf);
      const hashOk = !!p.fields.sha256 && hashesEqual(p.fields.sha256, registeredSha256);
      const proofOk = await verifyMerkleProof(leaf, p.proof, p.merkleRoot);
      const local = [
        line(leafOk, 'Leaf recomputed from the ledger-event fields'),
        line(hashOk, 'The leaf names the registered SHA-256'),
        line(proofOk, `The Merkle proof (${p.proof.length} step(s)) leads to the batch root`),
      ];
      if (p.network === 'OTS' || !p.contract) {
        out.replaceChildren(
          result(
            leafOk && hashOk && proofOk ? 'wait' : 'bad',
            leafOk && hashOk && proofOk
              ? 'Proof valid; calendar receipt only'
              : 'Proof does not verify',
            'This batch was stamped with OpenTimestamps. Its Bitcoin attestation is pending and cannot be checked in the browser.',
          ),
          h('ul', { class: 'checks' }, ...local),
        );
        return;
      }
      let chainRoot: string | null = null;
      let reached = true;
      try {
        chainRoot = await rootOnChain(p.contract, p.batchId);
      } catch {
        reached = false;
      }
      const chainOk = reached && !!chainRoot && hashesEqual(chainRoot, p.merkleRoot);
      const all = leafOk && hashOk && proofOk && chainOk;
      const explorer = p.explorerUrl ?? (p.txHash ? `${EXPLORER}/tx/${p.txHash}` : null);
      out.replaceChildren(
        !reached
          ? result(
              'off',
              'Could not reach the public chain',
              'The Amoy RPC did not answer. The proof itself was checked on this device; try the chain check again later.',
            )
          : all
            ? result(
                'ok',
                '✓ Anchored on Polygon Amoy',
                `The root stored on chain for batch ${p.batchId} covers this record. It shows the record existed when the batch was anchored, nothing about whether its content is true.`,
              )
            : result(
                'bad',
                'Public anchor does not match',
                'The proof or the on-chain root disagrees with this record. Do not rely on it.',
              ),
        h(
          'ul',
          { class: 'checks' },
          ...local,
          reached
            ? line(
                chainOk,
                `roots[${p.batchId}] read from a public Amoy node equals the batch root`,
              )
            : null,
        ),
        h(
          'dl',
          {},
          h('dt', {}, 'Batch root'),
          h('dd', { class: 'mono' }, p.merkleRoot),
          h('dt', {}, 'Contract'),
          h(
            'dd',
            { class: 'mono' },
            h(
              'a',
              { href: `${EXPLORER}/address/${p.contract}`, rel: 'noopener', target: '_blank' },
              p.contract,
            ),
          ),
          h('dt', {}, 'Transaction'),
          h(
            'dd',
            { class: 'mono' },
            explorer
              ? h('a', { href: explorer, rel: 'noopener', target: '_blank' }, p.txHash ?? explorer)
              : '—',
          ),
        ),
      );
      button.disabled = false;
    })().catch(() => {
      out.replaceChildren(
        result(
          'off',
          'Could not check the proof',
          'Something went wrong in this browser. Try again.',
        ),
      );
      button.disabled = false;
    });
  });

  return h(
    'section',
    { class: 'card', 'aria-labelledby': 'anchor-h' },
    h('h2', { id: 'anchor-h' }, 'Public anchor'),
    h('p', {}, anchorSummary(p)),
    button,
    out,
  );
}
