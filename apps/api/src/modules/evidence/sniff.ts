/**
 * Content-type check at ingest (security checklist, spec §20.2 "upload content-type sniffing"). The first bytes of
 * an upload are compared with well-known file signatures. The result is an observed fact shown next to the declared
 * type; it never rejects or alters evidence (a mislabelled file is still evidence, and the original is kept as
 * received). Content is always served with its declared type plus `nosniff` and a sandboxing CSP, so a mislabel
 * cannot turn into active content in the browser.
 */

/** Bytes needed by the longest signature below. */
export const SNIFF_BYTES = 16;

const ascii = (b: Buffer, at: number, s: string) =>
  b.length >= at + s.length && b.toString('latin1', at, at + s.length) === s;
const bytes = (b: Buffer, sig: number[]) =>
  b.length >= sig.length && sig.every((v, i) => b[i] === v);

/** Detected MIME type of a file from its first bytes, or null when no known signature matches (e.g. plain text). */
export function detectType(head: Buffer): string | null {
  if (bytes(head, [0xff, 0xd8, 0xff])) return 'image/jpeg';
  if (bytes(head, [0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a])) return 'image/png';
  if (ascii(head, 0, 'GIF87a') || ascii(head, 0, 'GIF89a')) return 'image/gif';
  if (ascii(head, 0, 'RIFF')) {
    if (ascii(head, 8, 'WEBP')) return 'image/webp';
    if (ascii(head, 8, 'WAVE')) return 'audio/wav';
    if (ascii(head, 8, 'AVI ')) return 'video/x-msvideo';
  }
  if (ascii(head, 4, 'ftyp')) {
    const brand = head.toString('latin1', 8, 12);
    if (['heic', 'heix', 'heim', 'heis', 'mif1', 'msf1'].includes(brand)) return 'image/heic';
    if (brand === 'qt  ') return 'video/quicktime';
    if (brand === 'M4A ' || brand === 'M4B ') return 'audio/mp4';
    if (brand.startsWith('3g')) return 'video/3gpp';
    return 'video/mp4';
  }
  if (ascii(head, 0, '%PDF-')) return 'application/pdf';
  if (bytes(head, [0x1a, 0x45, 0xdf, 0xa3])) return 'video/webm';
  if (ascii(head, 0, 'OggS')) return 'audio/ogg';
  if (ascii(head, 0, 'fLaC')) return 'audio/flac';
  if (
    ascii(head, 0, 'ID3') ||
    bytes(head, [0xff, 0xfb]) ||
    bytes(head, [0xff, 0xf3]) ||
    bytes(head, [0xff, 0xf2])
  )
    return 'audio/mpeg';
  if (ascii(head, 0, 'PK\x03\x04')) return 'application/zip';
  if (bytes(head, [0xd0, 0xcf, 0x11, 0xe0, 0xa1, 0xb1, 0x1a, 0xe1]))
    return 'application/x-ole-storage';
  if (ascii(head, 0, '{\\rtf')) return 'application/rtf';
  if (bytes(head, [0x49, 0x49, 0x2a, 0x00]) || bytes(head, [0x4d, 0x4d, 0x00, 0x2a]))
    return 'image/tiff';
  return null;
}

/** Declared types that are consistent with each detected signature (containers hold several formats). */
const COMPATIBLE: Record<string, (declared: string) => boolean> = {
  'image/jpeg': (d) => ['image/jpeg', 'image/jpg', 'image/pjpeg'].includes(d),
  'image/heic': (d) =>
    ['image/heic', 'image/heif', 'image/heic-sequence', 'image/heif-sequence'].includes(d),
  'video/mp4': (d) =>
    ['video/mp4', 'video/x-m4v', 'audio/mp4', 'video/quicktime', 'video/3gpp'].includes(d),
  'video/quicktime': (d) => ['video/quicktime', 'video/mp4'].includes(d),
  'audio/mp4': (d) => ['audio/mp4', 'audio/x-m4a', 'audio/m4a', 'video/mp4'].includes(d),
  'video/3gpp': (d) => ['video/3gpp', 'audio/3gpp', 'video/mp4'].includes(d),
  'video/webm': (d) =>
    ['video/webm', 'audio/webm', 'video/x-matroska', 'audio/x-matroska'].includes(d),
  'audio/ogg': (d) => ['audio/ogg', 'video/ogg', 'application/ogg', 'audio/opus'].includes(d),
  'audio/wav': (d) => ['audio/wav', 'audio/x-wav', 'audio/wave', 'audio/vnd.wave'].includes(d),
  'audio/mpeg': (d) => ['audio/mpeg', 'audio/mp3', 'audio/x-mp3'].includes(d),
  'audio/flac': (d) => ['audio/flac', 'audio/x-flac'].includes(d),
  'video/x-msvideo': (d) => ['video/x-msvideo', 'video/avi', 'video/msvideo'].includes(d),
  'application/zip': (d) =>
    d === 'application/zip' ||
    d === 'application/x-zip-compressed' ||
    d === 'application/epub+zip' ||
    d.startsWith('application/vnd.openxmlformats-officedocument') ||
    d.startsWith('application/vnd.oasis.opendocument'),
  'application/x-ole-storage': (d) =>
    d === 'application/msword' || d.startsWith('application/vnd.ms-'),
  'application/rtf': (d) => ['application/rtf', 'text/rtf'].includes(d),
};

/**
 * Whether the declared type agrees with the bytes: true / false, or null when the bytes match no known signature
 * (plain text and many other formats have none — unknown is not a mismatch).
 */
export function typeAgrees(declared: string, detected: string | null): boolean | null {
  if (detected === null) return null;
  const d = declared.toLowerCase();
  const ok = COMPATIBLE[detected];
  return ok ? ok(d) : d === detected;
}
