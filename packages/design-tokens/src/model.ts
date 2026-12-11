// Typed view of tokens.json + helpers shared by the generator and tests.
import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { dirname, join } from 'node:path';

export type Hex = string;
export type ThemeName = 'dark' | 'light';
export type ColorGroups = Record<string, Record<string, Hex>>;

export interface TypeSpec {
  font: 'display' | 'ui' | 'mono';
  size: number;
  line: number;
  weight: number;
  tracking: number;
}

export interface Tokens {
  color: Record<ThemeName, ColorGroups>;
  font: Record<'display' | 'ui' | 'mono', { family: string; file: string; fallback: string }>;
  /** Bundled fonts for Hindi (Devanagari) and Kannada text, tried after every family (spec §19.2). */
  scriptFallback: Array<{ family: string; file: string; license: string; unicodeRange: string }>;
  type: Record<string, TypeSpec>;
  space: Record<string, number>;
  radius: Record<string, number>;
  focus: { width: number; offset: number };
  touch: { min: number };
  motion: {
    duration: Record<string, number>;
    easing: Record<string, [number, number, number, number]>;
  };
  breakpoint: Record<string, number>;
}

export const PKG_ROOT = join(dirname(fileURLToPath(import.meta.url)), '..');

export function loadTokens(): Tokens {
  return JSON.parse(readFileSync(join(PKG_ROOT, 'tokens.json'), 'utf8')) as Tokens;
}

/** Flattens `{bg:{base:'#..'}}` to `[['bg-base','#..'], ...]` in a stable order. */
export function flattenColors(groups: ColorGroups): Array<[string, Hex]> {
  const out: Array<[string, Hex]> = [];
  for (const [group, entries] of Object.entries(groups)) {
    for (const [name, hex] of Object.entries(entries)) out.push([`${group}-${kebab(name)}`, hex]);
  }
  return out;
}

export function kebab(s: string): string {
  return s.replace(/([a-z0-9])([A-Z])/g, '$1-$2').toLowerCase();
}

export function camel(s: string): string {
  return s.replace(/[-_]+(\w)/g, (_m, c: string) => c.toUpperCase());
}

/** WCAG 2.x relative luminance of an opaque #RRGGBB colour. */
export function luminance(hex: Hex): number {
  const h = hex.replace('#', '').slice(0, 6);
  const [r, g, b] = [0, 2, 4].map((i) => {
    const c = parseInt(h.slice(i, i + 2), 16) / 255;
    return c <= 0.03928 ? c / 12.92 : ((c + 0.055) / 1.055) ** 2.4;
  }) as [number, number, number];
  return 0.2126 * r + 0.7152 * g + 0.0722 * b;
}

export function contrast(a: Hex, b: Hex): number {
  const [la, lb] = [luminance(a), luminance(b)];
  return (Math.max(la, lb) + 0.05) / (Math.min(la, lb) + 0.05);
}
