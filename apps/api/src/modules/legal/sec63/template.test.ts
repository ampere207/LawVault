import { describe, expect, it } from 'vitest';
import { autofill } from './autofill';
import {
  invalidValues,
  missingRequired,
  parseTemplate,
  partFields,
  sec63Template,
} from './template';

describe('BSA s.63 Schedule template', () => {
  const t = sec63Template();

  it('is pinned to the registered BSA Gazette file', () => {
    expect(t.source).toMatchObject({
      key: 'bsa-2023',
      sha256: '31ee68ea57b5303bf6697b5d8cb2004b9eb9180d7e9cbcbbdbf5bccab7cda5c1',
    });
    expect(t.heading).toEqual(['THE SCHEDULE', '[See section 63(4)(c)]', 'CERTIFICATE']);
    expect(t.parts.A.filledBy).toBe('(To be filled by the Party)');
    expect(t.parts.B.filledBy).toBe('(To be filled by the Expert)');
  });

  it('Part A has the lawful-control statement; Part B (expert) does not', () => {
    expect(partFields(t, 'A')).toContain('control');
    expect(partFields(t, 'B')).not.toContain('control');
    expect(t.parts.A.lines.at(-4)).toBe('(Name and signature)');
    expect(t.parts.B.lines.at(-4)).toBe('(Name, designation and signature)');
  });

  it('refuses a template whose lines use an undefined blank', () => {
    const broken = `version: sec63-schedule-2023.9
source: { key: x, sha256: ${'a'.repeat(64)}, reference: r }
heading: [H]
fields: {}
parts:
  A: { title: A, filledBy: f, lines: ['I, {name}'] }
  B: { title: B, filledBy: f, lines: ['x'] }
`;
    expect(() => parseTemplate(broken)).toThrow(/\{name\}/);
  });

  it('lists empty required fields, including "Other" details once Other is ticked', () => {
    const base = {
      name: 'A. Officer',
      relation: 'B',
      residence: 'C',
      sources: ['Mobile'],
      control: ['Operated'],
      hashValue: 'f'.repeat(64),
      hashAlgorithms: ['SHA256'],
      date: '08/12/2026',
      time: '14:30',
      place: 'Mysuru',
    };
    expect(missingRequired(t, 'A', base)).toEqual([]);
    expect(missingRequired(t, 'A', { ...base, sources: ['Mobile', 'Other'] })).toEqual([
      'sourceOther',
    ]);
    expect(missingRequired(t, 'A', { ...base, place: ' ' })).toEqual(['place']);
    expect(missingRequired(t, 'B', { ...base, control: [] })).toEqual([]);
  });

  it('rejects values that are not on the form', () => {
    expect(invalidValues(t, 'A', { sources: ['Phone'] })).toEqual([
      'sources: "Phone" is not an option',
    ]);
    expect(invalidValues(t, 'B', { control: ['Owned'] })).toEqual([
      'control: not a field of Part B',
    ]);
    expect(invalidValues(t, 'A', { date: '2026-12-08', time: '25:00' })).toEqual([
      'date: use DD/MM/YYYY',
      'time: use 24-hour HH:MM',
    ]);
  });

  it('auto-fills only recorded facts, each with its source, and leaves signing details to the person', () => {
    const { values, context } = autofill({
      part: 'A',
      evidence: {
        code: 'LV-EV-2026-000001',
        title: 'Seized phone photo',
        sha256: 'ab'.repeat(32),
        mediaType: 'IMAGE',
        mimeType: 'image/jpeg',
        sizeBytes: 2048n,
        originalFilename: 'IMG_1.jpg',
        source: 'DEVICE_SIGNED',
        registeredTxId: 'tx-1',
        registeredAt: new Date('2026-12-08T10:00:00Z'),
      },
      device: {
        id: 'dev-1',
        platform: 'android',
        model: 'Pixel 8',
        securityLevel: 'STRONGBOX',
        registeredTxId: 'tx-0',
      },
      capture: { capturedAt: null, capturedAtSource: null, uncertaintySec: null },
      tsa: null,
      signerName: 'Meera Rao',
      checks: [],
      custody: [],
    });
    expect(values.hashValue?.value).toBe('ab'.repeat(32));
    expect(values.hashAlgorithms?.value).toEqual(['SHA256']);
    expect(values.sources?.value).toEqual(['Mobile']);
    expect(values.makeModel?.source).toMatch(/device claim/);
    for (const k of [
      'relation',
      'residence',
      'control',
      'date',
      'time',
      'place',
      'serial',
      'color',
    ])
      expect(values[k]).toBeUndefined();
    expect(context.find((c) => c.label === 'Capture time')).toMatchObject({
      value: 'Not recorded',
      source: 'Missing',
    });
  });
});
