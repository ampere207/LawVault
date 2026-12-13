// WCAG 2.2 AA checks for every token pairing the UI is allowed to use (spec §19.2, ADR-004).
import { describe, expect, it } from 'vitest';
import { contrast, loadTokens, type ThemeName } from '../src/model.ts';

const t = loadTokens();
const THEMES: ThemeName[] = ['dark', 'light'];
const SURFACES = ['base', 'raised', 'overlay', 'sunken'] as const;

/** Body text (≥ 4.5:1). `ink.*` are the state colours for text (ADR-004 addendum 2026-12-13). */
const BODY_TEXT = [
  ['text', 'primary'],
  ['text', 'secondary'],
  ['ink', 'verified'],
  ['ink', 'mismatch'],
  ['ink', 'pending'],
  ['ink', 'unavailable'],
] as const;
/**
 * Large text / UI glyphs, icons, borders of state chips (≥ 3:1). Per ADR-004 these colours are not used
 * for body-size text; chips pair them with an icon and primary-coloured text.
 */
const UI_COLOURS = [
  ['text', 'tertiary'],
  ['brand', 'brass'],
  ['state', 'verified'],
  ['state', 'mismatch'],
  ['state', 'pending'],
  ['state', 'unavailable'],
  ['truth', 'observed'],
  ['truth', 'suggested'],
  ['truth', 'confirmed'],
  ['org', 'police'],
  ['org', 'fsl'],
  ['org', 'court'],
] as const;

const hex = (theme: ThemeName, group: string, name: string): string => {
  const v = t.color[theme][group]?.[name];
  if (!v) throw new Error(`missing token ${theme}.${group}.${name}`);
  return v;
};

describe.each(THEMES)('%s theme contrast', (theme) => {
  for (const surface of SURFACES) {
    const bg = hex(theme, 'bg', surface);
    it.each(BODY_TEXT)(`%s.%s on bg.${surface} >= 4.5`, (g, n) => {
      expect(contrast(hex(theme, g, n), bg)).toBeGreaterThanOrEqual(4.5);
    });
    it.each(UI_COLOURS)(`%s.%s on bg.${surface} >= 3`, (g, n) => {
      expect(contrast(hex(theme, g, n), bg)).toBeGreaterThanOrEqual(3);
    });
  }

  it('text on brass buttons >= 4.5', () => {
    expect(
      contrast(hex(theme, 'on', 'brass'), hex(theme, 'brand', 'brass')),
    ).toBeGreaterThanOrEqual(4.5);
  });

  it('focus ring (brass) is visible against the page >= 3', () => {
    expect(contrast(hex(theme, 'brand', 'brass'), hex(theme, 'bg', 'base'))).toBeGreaterThanOrEqual(
      3,
    );
  });
});

describe('theme parity', () => {
  it('dark and light define exactly the same colour keys', () => {
    const keys = (th: ThemeName) =>
      Object.entries(t.color[th])
        .flatMap(([g, e]) => Object.keys(e).map((k) => `${g}.${k}`))
        .sort();
    expect(keys('light')).toEqual(keys('dark'));
  });
});

describe('spec §19.2 exact values', () => {
  it('dark palette matches the spec table', () => {
    expect(t.color.dark.bg).toEqual({
      base: '#070A10',
      raised: '#0D121B',
      overlay: '#131A25',
      sunken: '#05070B',
    });
    expect(t.color.dark.brand).toEqual({ brass: '#D6A84E', brassSoft: '#F1CD82' });
    expect(t.color.dark.state).toEqual({
      verified: '#3DD68C',
      mismatch: '#FF5C5C',
      pending: '#F5A524',
      unavailable: '#8A94A6',
    });
    expect(t.color.dark.truth).toEqual({
      observed: '#E9EDF3',
      suggested: '#8B7CF6',
      confirmed: '#D6A84E',
    });
    expect(t.color.dark.org).toEqual({ police: '#5B8CFF', fsl: '#2EC4B6', court: '#C77DFF' });
  });
  it('light values given by the spec are used verbatim', () => {
    const l = t.color.light;
    expect([
      l.bg?.base,
      l.bg?.raised,
      l.text?.primary,
      l.brand?.brass,
      l.state?.verified,
      l.state?.mismatch,
      l.truth?.suggested,
    ]).toEqual(['#F6F3EC', '#FFFFFF', '#11151D', '#8F6412', '#138A52', '#C62828', '#5B49D6']);
  });
  it('type scale matches the spec', () => {
    const sz = Object.fromEntries(
      Object.entries(t.type).map(([k, v]) => [k, `${v.size}/${v.line}`]),
    );
    expect(sz).toEqual({
      'display-xl': '40/48',
      'display-l': '32/40',
      title: '22/28',
      heading: '18/24',
      body: '15/22',
      'body-s': '13/18',
      caption: '12/16',
      mono: '13/18',
    });
  });
  it('motion durations match the spec', () => {
    expect(t.motion.duration).toEqual({ micro: 120, standard: 200, emphasis: 320, seal: 600 });
  });
});
