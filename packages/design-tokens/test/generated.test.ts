// Generated artefacts must reflect tokens.json (CI also re-runs the generator and diffs).
import { readFileSync } from 'node:fs';
import { join } from 'node:path';
import { describe, expect, it } from 'vitest';
import { PKG_ROOT, flattenColors, loadTokens } from '../src/model.ts';

const t = loadTokens();
const read = (p: string) => readFileSync(join(PKG_ROOT, p), 'utf8');

describe('generated outputs', () => {
  it('tokens.css carries every dark and light colour', () => {
    const css = read('generated/tokens.css');
    for (const theme of ['dark', 'light'] as const)
      for (const [k, v] of flattenColors(t.color[theme]))
        expect(css).toContain(`--lv-color-${k}: ${v};`);
  });
  it('Tailwind theme removes the default palette and maps every token', () => {
    const css = read('generated/theme.css');
    expect(css).toContain('--color-*: initial;');
    for (const [k] of flattenColors(t.color.dark))
      expect(css).toContain(`--color-${k}: var(--lv-color-${k});`);
  });
  it('Dart LvTokens carries every dark colour as ARGB', () => {
    const dart = read('../../apps/mobile/lib/core/design_system/tokens/lv_tokens.g.dart');
    for (const [, v] of flattenColors(t.color.dark)) {
      const h = v.replace('#', '').toUpperCase();
      const argb = h.length === 8 ? `${h.slice(6)}${h.slice(0, 6)}` : `FF${h}`;
      expect(dart).toContain(`Color(0x${argb})`);
    }
  });
});
