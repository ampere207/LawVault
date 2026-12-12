import { Injectable, Logger } from '@nestjs/common';
import { config } from '../../../common/config';
import type { StatusEntry, StatusList } from './attestation';

const DEFAULT_MAX_AGE_S = 86_400;
const MAX_BYTES = 8 * 1024 * 1024;

/**
 * Google's attestation status list (https://android.googleapis.com/attestation/status), cached for as long as its
 * Cache-Control allows. When it cannot be read the answer is null: revocation is then "not checked", which is
 * reported as such and never as "not revoked".
 */
@Injectable()
export class AttestationStatusList {
  private readonly log = new Logger(AttestationStatusList.name);
  private cached: { list: Record<string, StatusEntry>; until: number } | null = null;
  /** Test seam. */
  fetchFn: typeof fetch = fetch;

  async get(now = Date.now()): Promise<StatusList> {
    const url = config().ATTESTATION_STATUS_URL;
    if (!url) return null;
    if (this.cached && this.cached.until > now) return this.cached.list;
    try {
      const res = await this.fetchFn(url, { signal: AbortSignal.timeout(15_000) });
      if (!res.ok) throw new Error(`HTTP ${res.status}`);
      const body = await res.arrayBuffer();
      if (body.byteLength > MAX_BYTES) throw new Error('status list too large');
      const json = JSON.parse(Buffer.from(body).toString('utf8')) as { entries?: unknown };
      if (!json.entries || typeof json.entries !== 'object') throw new Error('no entries');
      const maxAge = /max-age=(\d+)/.exec(res.headers.get('cache-control') ?? '')?.[1];
      this.cached = {
        list: json.entries as Record<string, StatusEntry>,
        until: now + Math.min(Number(maxAge ?? DEFAULT_MAX_AGE_S), DEFAULT_MAX_AGE_S) * 1000,
      };
      return this.cached.list;
    } catch (e) {
      this.log.warn(`attestation status list unavailable: ${(e as Error).message}`);
      // A stale list is better than none, and it is still Google's list.
      return this.cached?.list ?? null;
    }
  }
}
