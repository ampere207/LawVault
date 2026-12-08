import { openAsBlob } from 'node:fs';
import { Readable } from 'node:stream';
import type { ReadableStream as WebReadableStream } from 'node:stream/web';
import { BlobStore, ObjectMissing, StoreUnavailable } from './ports';

const sleep = (ms: number) => new Promise((r) => setTimeout(r, ms));

/** Fetch that fails fast if the server does not start answering within `ms` (the body may then stream freely). */
async function fetchWithHeaderTimeout(url: string, init: RequestInit, ms: number) {
  const ctrl = new AbortController();
  const timer = setTimeout(() => ctrl.abort(), ms);
  try {
    return await fetch(url, { ...init, signal: ctrl.signal });
  } finally {
    clearTimeout(timer);
  }
}

/**
 * Primary store: private IPFS behind IPFS Cluster (spec §10.4). Writes go through the cluster `add` endpoint with
 * an explicit replication factor, then wait until that many peers report the CID as pinned. Reads use the Kubo
 * RPC of each node in turn. The CID addresses the LVENC1 ciphertext, so it reveals nothing about the evidence.
 */
export class IpfsClusterStore extends BlobStore {
  readonly backend = 'IPFS' as const;

  constructor(
    private readonly clusterUrl: string,
    private readonly kuboUrls: string[],
    private readonly replication: number,
    private readonly pinTimeoutMs = 60_000,
  ) {
    super();
  }

  async ready(): Promise<void> {
    const r = await fetchWithHeaderTimeout(`${this.clusterUrl}/id`, {}, 5_000).catch(() => null);
    if (!r?.ok) throw new StoreUnavailable('IPFS', 'cluster API not reachable');
  }

  async put(file: string, _size: number, _key: string): Promise<string> {
    const form = new FormData();
    form.append('file', await openAsBlob(file), 'evidence.lvenc');
    const q = new URLSearchParams({
      'replication-min': String(this.replication),
      'replication-max': String(this.replication),
      'cid-version': '1',
      'raw-leaves': 'true',
    });
    let res: Response;
    try {
      res = await fetch(`${this.clusterUrl}/add?${q.toString()}`, { method: 'POST', body: form });
    } catch (e) {
      throw new StoreUnavailable('IPFS', `add failed: ${(e as Error).message}`);
    }
    const text = await res.text();
    if (!res.ok) throw new StoreUnavailable('IPFS', `add returned ${res.status}`);
    const cid = parseAddedCid(text);
    if (!cid) throw new StoreUnavailable('IPFS', 'add returned no CID');
    await this.waitPinned(cid);
    return cid;
  }

  /** Waits until `replication` cluster peers report the CID as pinned. */
  private async waitPinned(cid: string) {
    const deadline = Date.now() + this.pinTimeoutMs;
    while (Date.now() < deadline) {
      const r = await fetchWithHeaderTimeout(`${this.clusterUrl}/pins/${cid}`, {}, 5_000).catch(
        () => null,
      );
      if (r?.ok) {
        const body = (await r.json()) as { peer_map?: Record<string, { status?: string }> };
        const pinned = Object.values(body.peer_map ?? {}).filter((p) => p.status === 'pinned');
        if (pinned.length >= this.replication) return;
      }
      await sleep(300);
    }
    throw new StoreUnavailable('IPFS', `CID not pinned on ${this.replication} peers in time`);
  }

  async get(cid: string): Promise<AsyncIterable<Uint8Array>> {
    if (!/^[a-z2-7]{20,}$/i.test(cid)) throw new StoreUnavailable('IPFS', 'bad CID');
    for (const base of this.kuboUrls) {
      const res = await fetchWithHeaderTimeout(
        `${base}/api/v0/cat?arg=${encodeURIComponent(cid)}`,
        { method: 'POST' },
        15_000,
      ).catch(() => null);
      if (res?.ok && res.body) return Readable.fromWeb(res.body as WebReadableStream<Uint8Array>);
    }
    throw new StoreUnavailable('IPFS', 'no node returned the object');
  }

  /**
   * Asks each Kubo node, offline (no network lookup), whether it holds the root block. One node holding it is
   * enough; every reachable node answering "not found" means MISSING; no node answering means UNAVAILABLE.
   */
  async stat(cid: string): Promise<void> {
    if (!/^[a-z2-7]{20,}$/i.test(cid)) throw new ObjectMissing('IPFS', 'bad CID');
    let reachable = 0;
    for (const base of this.kuboUrls) {
      const res = await fetchWithHeaderTimeout(
        `${base}/api/v0/block/stat?arg=${encodeURIComponent(cid)}&offline=true`,
        { method: 'POST' },
        5_000,
      ).catch(() => null);
      if (!res) continue;
      reachable++;
      if (res.ok) return;
      await res.body?.cancel();
    }
    if (reachable === 0) throw new StoreUnavailable('IPFS', 'no node answered');
    throw new ObjectMissing('IPFS', `not held by any of ${reachable} reachable node(s)`);
  }
}

/** The cluster `add` endpoint answers with one JSON object per line (or a JSON array); the root is the last one. */
export function parseAddedCid(text: string): string | null {
  const items: unknown[] = [];
  const trimmed = text.trim();
  if (trimmed.startsWith('[')) items.push(...(JSON.parse(trimmed) as unknown[]));
  else for (const line of trimmed.split('\n')) if (line.trim()) items.push(JSON.parse(line));
  const last = items.at(-1) as { cid?: string | { '/': string } } | undefined;
  const cid = last?.cid;
  if (typeof cid === 'string') return cid;
  if (cid && typeof cid === 'object' && typeof cid['/'] === 'string') return cid['/'];
  return null;
}
