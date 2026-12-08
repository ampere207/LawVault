import { describe, expect, it } from 'vitest';
import { OpenTimestampsAnchor } from './ports';

const batch = { batchId: 1, root: 'ab'.repeat(32), fromBlock: 1, toBlock: 2, eventCount: 3 };

describe('OpenTimestampsAnchor', () => {
  it('posts the 32 raw root bytes to the calendar and keeps the receipt', async () => {
    let seen: { url: string; body: Buffer } | null = null;
    const fake = ((url: string, init: RequestInit) => {
      seen = { url, body: init.body as Buffer };
      return Promise.resolve(new Response(new Uint8Array([1, 2, 3]), { status: 200 }));
    }) as unknown as typeof fetch;
    const s = await new OpenTimestampsAnchor('https://cal.example/', fake).submit(batch);
    const req = seen as { url: string; body: Buffer } | null;
    expect(req?.url).toBe('https://cal.example/digest');
    expect(req?.body.toString('hex')).toBe(batch.root);
    expect(s).toMatchObject({ network: 'OTS', final: true, txHash: null });
    expect([...(s.otsReceipt ?? [])]).toEqual([1, 2, 3]);
  });

  it('a calendar error is retryable, not a receipt', async () => {
    const fake = (() =>
      Promise.resolve(new Response('busy', { status: 503 }))) as unknown as typeof fetch;
    await expect(
      new OpenTimestampsAnchor('https://cal.example', fake).submit(batch),
    ).rejects.toThrow(/HTTP 503/);
  });
});
