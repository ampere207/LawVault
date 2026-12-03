import { createHash, randomBytes } from 'node:crypto';
import { describe, expect, it } from 'vitest';
import { encryptLvenc1, Lvenc1Error, openLvenc1, type Lvenc1Header } from './lvenc1';

const sha = (b: Buffer) => createHash('sha256').update(b).digest('hex');

async function collect(it: AsyncIterable<Buffer>) {
  const out: Buffer[] = [];
  for await (const b of it) out.push(b);
  return Buffer.concat(out);
}

/** Yields the buffer in uneven slices, like a network stream. */
async function* pieces(b: Buffer, size = 7_777) {
  for (let i = 0; i < b.length; i += size) yield b.subarray(i, i + size);
}

const CHUNK = 64 * 1024; // small chunks so tests cover many of them quickly
const dek = randomBytes(32);

async function seal(plain: Buffer, chunk = CHUNK) {
  return collect(
    encryptLvenc1(pieces(plain), dek, {
      chunk,
      kekId: 'transit/keys/case-x',
      kekVersion: 1,
      dekWrapped: 'vault:v1:abc',
      plainSha256: sha(plain),
      plainSize: plain.length,
    }),
  );
}

async function unseal(cipher: Buffer, key = dek) {
  const s = await openLvenc1(pieces(cipher, 5_003));
  return { header: s.header, plain: await collect(s.plaintext(key)) };
}

/** Offset of chunk i's ciphertext within the file. */
function chunkOffset(cipher: Buffer, i: number, chunk = CHUNK) {
  return 4 + cipher.readUInt32BE(0) + i * (chunk + 16);
}

describe('LVENC1', () => {
  for (const size of [0, 1, CHUNK - 1, CHUNK, CHUNK + 1, 3 * CHUNK + 123]) {
    it(`round-trips ${size} bytes`, async () => {
      const plain = randomBytes(size);
      const cipher = await seal(plain);
      const { header, plain: back } = await unseal(cipher);
      expect(back.equals(plain)).toBe(true);
      expect(header).toMatchObject<Partial<Lvenc1Header>>({
        fmt: 'LVENC1',
        alg: 'AES-256-GCM',
        plainSize: size,
        plainSha256: sha(plain),
      });
      expect(cipher.length).toBe(
        chunkOffset(cipher, 0) + Math.max(1, Math.ceil(size / CHUNK)) * 16 + size,
      );
    });
  }

  it('never contains the plaintext or the DEK', async () => {
    const plain = Buffer.from('confidential witness statement '.repeat(100));
    const cipher = await seal(plain);
    expect(cipher.includes(plain.subarray(0, 32))).toBe(false);
    expect(cipher.includes(dek)).toBe(false);
    expect(cipher.toString('latin1')).not.toContain(dek.toString('base64'));
  });

  it('uses a fresh nonce prefix per object (same input → different ciphertext)', async () => {
    const plain = randomBytes(1000);
    expect((await seal(plain)).equals(await seal(plain))).toBe(false);
  });

  const plain = randomBytes(3 * CHUNK + 10);

  it('rejects a flipped ciphertext bit', async () => {
    const cipher = await seal(plain);
    const at = chunkOffset(cipher, 1) + 5;
    cipher.writeUInt8((cipher.readUInt8(at) ^ 1) & 0xff, at);
    await expect(unseal(cipher)).rejects.toEqual(new Lvenc1Error('AUTH'));
  });

  it('rejects swapped chunks', async () => {
    const cipher = await seal(plain);
    const a = chunkOffset(cipher, 0);
    const b = chunkOffset(cipher, 1);
    const len = CHUNK + 16;
    const c0 = Buffer.from(cipher.subarray(a, a + len));
    cipher.copy(cipher, a, b, b + len);
    c0.copy(cipher, b);
    await expect(unseal(cipher)).rejects.toEqual(new Lvenc1Error('AUTH'));
  });

  it('rejects truncation at a chunk boundary and dropped tails', async () => {
    const cipher = await seal(plain);
    await expect(unseal(cipher.subarray(0, chunkOffset(cipher, 3)))).rejects.toEqual(
      new Lvenc1Error('TRUNCATED'),
    );
    await expect(unseal(cipher.subarray(0, cipher.length - 1))).rejects.toEqual(
      new Lvenc1Error('TRUNCATED'),
    );
  });

  it('rejects appended bytes', async () => {
    const cipher = await seal(plain);
    await expect(unseal(Buffer.concat([cipher, Buffer.from([0])]))).rejects.toEqual(
      new Lvenc1Error('TRAILING'),
    );
  });

  it('rejects a modified header (e.g. a lowered plainSize)', async () => {
    const cipher = await seal(plain);
    const len = cipher.readUInt32BE(0);
    const header = JSON.parse(cipher.subarray(4, 4 + len).toString()) as Lvenc1Header;
    const forged = Buffer.from(JSON.stringify({ ...header, kekVersion: 2 }));
    const out = Buffer.alloc(4);
    out.writeUInt32BE(forged.length);
    await expect(unseal(Buffer.concat([out, forged, cipher.subarray(4 + len)]))).rejects.toEqual(
      new Lvenc1Error('AUTH'),
    );
  });

  it('rejects the wrong key', async () => {
    await expect(unseal(await seal(plain), randomBytes(32))).rejects.toEqual(
      new Lvenc1Error('AUTH'),
    );
  });

  it('refuses to encrypt when the plaintext does not match the declared hash', async () => {
    const run = collect(
      encryptLvenc1(pieces(plain), dek, {
        chunk: CHUNK,
        kekId: 'k',
        kekVersion: 1,
        dekWrapped: 'w',
        plainSha256: '0'.repeat(64),
        plainSize: plain.length,
      }),
    );
    await expect(run).rejects.toEqual(new Lvenc1Error('HASH'));
  });

  it('rejects garbage', async () => {
    await expect(
      openLvenc1(pieces(Buffer.from('not an lvenc file at all'))),
    ).rejects.toBeInstanceOf(Lvenc1Error);
  });
});
