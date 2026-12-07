import { readFileSync } from 'node:fs';
import { join } from 'node:path';
import { parse as parseYaml } from 'yaml';
import { z } from 'zod';

/** BSA s.63 Schedule template (template.yaml, transcribed from the registered Gazette text). */
const Field = z.object({
  label: z.string().min(1),
  type: z.enum(['text', 'multi', 'date', 'time']),
  required: z.boolean(),
  options: z.array(z.string()).optional(),
  /** Required only when another multi field has this option ticked. */
  requiredWhen: z.record(z.string(), z.string()).optional(),
});
const Part = z.object({
  title: z.string(),
  filledBy: z.string(),
  lines: z.array(z.string().min(1)),
});
const Template = z.object({
  version: z.string().regex(/^sec63-schedule-\d{4}\.\d+$/),
  source: z.object({
    key: z.string(),
    sha256: z.string().regex(/^[0-9a-f]{64}$/),
    reference: z.string(),
  }),
  heading: z.array(z.string()),
  fields: z.record(z.string(), Field),
  parts: z.object({ A: Part, B: Part }),
});

export type Sec63Template = z.infer<typeof Template>;
export type Sec63FieldDef = z.infer<typeof Field>;
export type PartKey = 'A' | 'B';
export type FieldValues = Record<string, string | string[]>;

const PLACEHOLDER = /\{([a-zA-Z]+)\}/g;

/** Field keys a part uses, in the order its printed lines show them. */
export function partFields(t: Sec63Template, part: PartKey): string[] {
  const keys: string[] = [];
  for (const line of t.parts[part].lines)
    for (const m of line.matchAll(PLACEHOLDER))
      if (!keys.includes(m[1] ?? '')) keys.push(m[1] ?? '');
  return keys;
}

export function parseTemplate(yamlText: string): Sec63Template {
  const t = Template.parse(parseYaml(yamlText));
  for (const part of ['A', 'B'] as const)
    for (const key of partFields(t, part))
      if (!t.fields[key])
        throw new Error(`template part ${part} uses {${key}} with no field definition`);
  for (const [key, f] of Object.entries(t.fields)) {
    if (f.type === 'multi' && !f.options?.length)
      throw new Error(`field ${key}: multi needs options`);
    for (const [other, opt] of Object.entries(f.requiredWhen ?? {}))
      if (!t.fields[other]?.options?.includes(opt))
        throw new Error(`field ${key}: requiredWhen names ${other}=${opt}, which is not an option`);
  }
  return t;
}

let cached: Sec63Template | null = null;
/** The template shipped with the API (copied next to the compiled file by the build). */
export function sec63Template(): Sec63Template {
  cached ??= parseTemplate(readFileSync(join(__dirname, 'template.yaml'), 'utf8'));
  return cached;
}

const filled = (v: string | string[] | undefined) =>
  Array.isArray(v) ? v.length > 0 : typeof v === 'string' && v.trim().length > 0;

/** Field keys that must be filled before a person can mark this part FINAL, and are not. */
export function missingRequired(t: Sec63Template, part: PartKey, values: FieldValues): string[] {
  return partFields(t, part).filter((key) => {
    const f = t.fields[key];
    if (!f || filled(values[key])) return false;
    if (f.required) return true;
    return Object.entries(f.requiredWhen ?? {}).some(([other, opt]) => {
      const v = values[other];
      return Array.isArray(v) && v.includes(opt);
    });
  });
}

/** Values that do not fit the template (unknown keys, options not on the form, wrong shapes). */
export function invalidValues(t: Sec63Template, part: PartKey, values: FieldValues): string[] {
  const allowed = new Set(partFields(t, part));
  const bad: string[] = [];
  for (const [key, v] of Object.entries(values)) {
    const f = t.fields[key];
    if (!f || !allowed.has(key)) bad.push(`${key}: not a field of Part ${part}`);
    else if (f.type === 'multi') {
      if (!Array.isArray(v)) bad.push(`${key}: expected a list of ticked options`);
      else
        for (const o of v) if (!f.options?.includes(o)) bad.push(`${key}: "${o}" is not an option`);
    } else if (typeof v !== 'string') bad.push(`${key}: expected text`);
    else if (f.type === 'date' && v && !/^\d{2}\/\d{2}\/\d{4}$/.test(v))
      bad.push(`${key}: use DD/MM/YYYY`);
    else if (f.type === 'time' && v && !/^([01]\d|2[0-3]):?[0-5]\d$/.test(v))
      bad.push(`${key}: use 24-hour HH:MM`);
  }
  return bad;
}
