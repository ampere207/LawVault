import { Contract, JsonRpcProvider, Wallet, ZeroHash } from 'ethers';

/** What one batch publishes (spec §9.8). `root` is lowercase hex without 0x. */
export interface AnchorBatch {
  batchId: number;
  root: string;
  fromBlock: number;
  toBlock: number;
  eventCount: number;
}

export type AnchorNetwork = 'POLYGON_AMOY' | 'OTS' | 'NOOP';

export interface Submitted {
  network: AnchorNetwork;
  txHash: string | null;
  chainId: number | null;
  contract: string | null;
  /** True when no further confirmation is needed (OTS calendar receipt, NOOP). */
  final: boolean;
  otsReceipt?: Buffer;
}

export type Confirmation =
  | { state: 'PENDING'; confirmations: number }
  | { state: 'CONFIRMED'; blockNumber: number; confirmations: number }
  | { state: 'REVERTED' };

/** Thrown when retrying cannot help (the batch id already holds another root, the tx reverted…). */
export class PermanentAnchorError extends Error {
  override readonly name = 'PermanentAnchorError';
}

/** Public anchoring port (spec §6.2): PolygonAnchor, OpenTimestampsAnchor, NoopAnchor. */
export abstract class AnchorPort {
  abstract readonly network: AnchorNetwork;
  abstract submit(b: AnchorBatch): Promise<Submitted>;
  /** Chain confirmations of a submitted tx (only for networks whose submit is not final). */
  abstract confirm(txHash: string, b: AnchorBatch): Promise<Confirmation>;
}

export const ANCHOR_ABI = [
  'function anchor(uint64 batchId, bytes32 root, uint64 fromBlock, uint64 toBlock, uint64 eventCount)',
  'function roots(uint64) view returns (bytes32)',
  'function owner() view returns (address)',
  'event Anchored(uint64 indexed batchId, bytes32 indexed root, uint64 fromBlock, uint64 toBlock, uint64 eventCount)',
];

/** LawVaultAnchor.sol on Polygon Amoy via ethers v6. The private key stays in this object, never in logs. */
export class PolygonAnchor extends AnchorPort {
  readonly network = 'POLYGON_AMOY' as const;
  static readonly CHAIN_ID = 80002;
  private readonly provider: JsonRpcProvider;
  private readonly contract: Contract;

  constructor(
    rpcUrl: string,
    privateKey: string,
    readonly address: string,
    private readonly confirmations: number,
  ) {
    super();
    this.provider = new JsonRpcProvider(rpcUrl, PolygonAnchor.CHAIN_ID, { staticNetwork: true });
    const wallet = new Wallet(privateKey, this.provider);
    this.contract = new Contract(address, ANCHOR_ABI, wallet);
  }

  private async published(batchId: number): Promise<string | null> {
    const r = String(await this.contract.getFunction('roots')(batchId));
    return r === ZeroHash ? null : r.slice(2).toLowerCase();
  }

  async submit(b: AnchorBatch): Promise<Submitted> {
    const meta = {
      network: this.network,
      chainId: PolygonAnchor.CHAIN_ID,
      contract: this.address,
      final: false,
    };
    // Idempotent retry: the batch may already be on chain from an attempt whose reply was lost.
    const existing = await this.published(b.batchId);
    if (existing && existing !== b.root)
      throw new PermanentAnchorError(`batch ${b.batchId} already holds a different root on chain`);
    if (existing) {
      const head = await this.provider.getBlockNumber();
      const filter = this.contract.filters['Anchored'];
      if (!filter) throw new Error('ABI has no Anchored event');
      const logs = await this.contract.queryFilter(
        filter(b.batchId),
        Math.max(0, head - 9_000),
        head,
      );
      const hit = logs.at(-1);
      if (!hit)
        throw new PermanentAnchorError(
          `batch ${b.batchId} is on chain but its transaction was not found in recent blocks`,
        );
      return { ...meta, txHash: hit.transactionHash };
    }
    const tx = (await this.contract.getFunction('anchor')(
      b.batchId,
      `0x${b.root}`,
      b.fromBlock,
      b.toBlock,
      b.eventCount,
    )) as { hash: string };
    return { ...meta, txHash: tx.hash };
  }

  async confirm(txHash: string, b: AnchorBatch): Promise<Confirmation> {
    const r = await this.provider.getTransactionReceipt(txHash);
    if (!r) return { state: 'PENDING', confirmations: 0 };
    if (r.status === 0) return { state: 'REVERTED' };
    const n = await r.confirmations();
    if (n < this.confirmations) return { state: 'PENDING', confirmations: n };
    // Read the root back from the contract: the receipt alone does not prove what was stored.
    const onChain = await this.published(b.batchId);
    if (onChain !== b.root)
      throw new PermanentAnchorError(
        `batch ${b.batchId}: root on chain differs from the batch root`,
      );
    return { state: 'CONFIRMED', blockNumber: r.blockNumber, confirmations: n };
  }
}

/**
 * OpenTimestamps fallback: posts the root to a public calendar and keeps the pending receipt. The receipt is a
 * calendar commitment; AnchorService.upgradeOtsReceipts asks again hourly and merges the Bitcoin path (ots.ts).
 */
export class OpenTimestampsAnchor extends AnchorPort {
  readonly network = 'OTS' as const;

  constructor(
    private readonly calendarUrl: string,
    private readonly fetchFn: typeof fetch = fetch,
  ) {
    super();
  }

  async submit(b: AnchorBatch): Promise<Submitted> {
    const res = await this.fetchFn(`${this.calendarUrl.replace(/\/$/, '')}/digest`, {
      method: 'POST',
      headers: {
        accept: 'application/vnd.opentimestamps.v1',
        'content-type': 'application/x-www-form-urlencoded',
      },
      body: Buffer.from(b.root, 'hex'),
      signal: AbortSignal.timeout(20_000),
    });
    if (!res.ok) throw new Error(`OpenTimestamps calendar answered HTTP ${res.status}`);
    const receipt = Buffer.from(await res.arrayBuffer());
    if (receipt.length === 0) throw new Error('OpenTimestamps calendar returned an empty receipt');
    return {
      network: this.network,
      txHash: null,
      chainId: null,
      contract: null,
      final: true,
      otsReceipt: receipt,
    };
  }

  confirm(): Promise<Confirmation> {
    return Promise.resolve({ state: 'CONFIRMED', blockNumber: 0, confirmations: 0 });
  }
}

/** Development: the root is computed and stored, and published nowhere. */
export class NoopAnchor extends AnchorPort {
  readonly network = 'NOOP' as const;
  submit(): Promise<Submitted> {
    return Promise.resolve({
      network: this.network,
      txHash: null,
      chainId: null,
      contract: null,
      final: true,
    });
  }
  confirm(): Promise<Confirmation> {
    return Promise.resolve({ state: 'CONFIRMED', blockNumber: 0, confirmations: 0 });
  }
}

/** DI token for the fallback port (ANCHOR_FALLBACK=ots); null when there is none. */
export const ANCHOR_FALLBACK = Symbol('ANCHOR_FALLBACK');
