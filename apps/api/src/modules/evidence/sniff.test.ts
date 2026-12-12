import { describe, expect, it } from 'vitest';
import { detectType, typeAgrees } from './sniff';

const b = (...x: number[]) => Buffer.from(x);
const s = (t: string) => Buffer.from(t, 'latin1');
const box = (brand: string) =>
  Buffer.concat([b(0, 0, 0, 0x18), s('ftyp'), s(brand), b(0, 0, 0, 0)]);

describe('detectType', () => {
  it.each([
    [b(0xff, 0xd8, 0xff, 0xe1, 0, 0), 'image/jpeg'],
    [b(0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a), 'image/png'],
    [s('GIF89a....'), 'image/gif'],
    [s('RIFF\0\0\0\0WEBPVP8 '), 'image/webp'],
    [s('RIFF\0\0\0\0WAVEfmt '), 'audio/wav'],
    [box('isom'), 'video/mp4'],
    [box('qt  '), 'video/quicktime'],
    [box('heic'), 'image/heic'],
    [box('M4A '), 'audio/mp4'],
    [box('3gp4'), 'video/3gpp'],
    [s('%PDF-1.7\n'), 'application/pdf'],
    [b(0x1a, 0x45, 0xdf, 0xa3, 1), 'video/webm'],
    [s('OggS\x00\x02'), 'audio/ogg'],
    [s('ID3\x04\x00'), 'audio/mpeg'],
    [s('PK\x03\x04\x14\0'), 'application/zip'],
    [b(0xd0, 0xcf, 0x11, 0xe0, 0xa1, 0xb1, 0x1a, 0xe1), 'application/x-ole-storage'],
    [s('{\\rtf1\\ansi'), 'application/rtf'],
    [b(0x49, 0x49, 0x2a, 0x00, 8), 'image/tiff'],
  ])('%s → %s', (head, type) => {
    expect(detectType(head)).toBe(type);
  });

  it('returns null for text, empty and short input', () => {
    expect(detectType(s('plain words'))).toBeNull();
    expect(detectType(Buffer.alloc(0))).toBeNull();
    expect(detectType(b(0xff))).toBeNull();
  });
});

describe('typeAgrees', () => {
  it('accepts declared types compatible with the container', () => {
    expect(typeAgrees('image/JPEG', 'image/jpeg')).toBe(true);
    expect(typeAgrees('video/quicktime', 'video/mp4')).toBe(true);
    expect(
      typeAgrees(
        'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
        'application/zip',
      ),
    ).toBe(true);
    expect(typeAgrees('application/msword', 'application/x-ole-storage')).toBe(true);
    expect(typeAgrees('image/gif', 'image/gif')).toBe(true);
  });

  it('flags a different type, and treats an unknown signature as unknown', () => {
    expect(typeAgrees('image/jpeg', 'image/png')).toBe(false);
    expect(typeAgrees('application/pdf', 'video/mp4')).toBe(false);
    expect(typeAgrees('text/html', 'application/zip')).toBe(false);
    expect(typeAgrees('text/plain', null)).toBeNull();
  });
});
