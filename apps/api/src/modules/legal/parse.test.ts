import { readFileSync } from 'node:fs';
import { join } from 'node:path';
import { describe, expect, it } from 'vitest';
import { parseAct, parseCitation, parseMappingCsv } from './parse';

const fixture = readFileSync(join(__dirname, '../../../test/fixtures/legal/test-act.txt'), 'utf8');

describe('parseAct (synthetic fixture, not law)', () => {
  const r = parseAct(fixture);
  const ids = r.sections.map((s) => `${s.section}${s.subsection ? `(${s.subsection})` : ''}`);

  it('skips the arrangement table and the schedule, keeps sections in order', () => {
    expect(ids).toEqual(['1', '2', '3', '4(1)', '4(2)', '4(3)', '7']);
    expect(r.sections.map((s) => s.ordinal)).toEqual([0, 1, 2, 3, 4, 5, 6]);
  });

  it('separates the title from the text and keeps the chapter', () => {
    const s3 = r.sections.find((s) => s.section === '3');
    expect(s3?.title).toBe('Duty to seal an evidence locker');
    expect(s3?.text).toMatch(/^Every custodian shall seal the locker/);
    expect(s3?.chapter).toBe('CHAPTER II — OF EVIDENCE LOCKERS');
  });

  it('does not take a numbered list inside a section for new sections', () => {
    const s2 = r.sections.find((s) => s.section === '2');
    expect(s2?.text).toContain('"custodian" means');
  });

  it('splits a long section by sub-section and warns on a numbering gap', () => {
    const subs = r.sections.filter((s) => s.section === '4');
    expect(subs.map((s) => s.title)).toEqual(Array(3).fill('Tampering with a sealed locker'));
    expect(subs[1]?.text).toMatch(/^\(2\) Whoever replaces the tape/);
    expect(r.warnings.join(' ')).toContain('jump from 4 to 7');
  });
});

describe('parseAct printing variants (synthetic, not law)', () => {
  it('accepts a dash straight after the section number', () => {
    const r = parseAct(
      'BE it enacted as follows:\n1. First rule.—Text one.\n2.—Second rule spanning\n   two lines.—Text two.\n',
    );
    expect(r.warnings).toEqual([]);
    expect(r.sections.map((s) => [s.section, s.title, s.text])).toEqual([
      ['1', 'First rule', 'Text one.'],
      ['2', 'Second rule spanning two lines', 'Text two.'],
    ]);
  });
});

describe('parseAct India Code consolidated prints (synthetic, not law)', () => {
  const toc = Array.from({ length: 22 }, (_, i) => `    ${i + 1}. Rule ${i + 1}.`);
  toc.splice(3, 0, '    3A. Inserted rule.');
  const raw = [
    'THE OLD TEST CODE',
    'ARRANGEMENT OF SECTIONS',
    ...toc,
    '     Preamble.—WHEREAS it is expedient to test; It is hereby enacted as follows:—',
    '     1. Rule 1.—Text one.',
    '1. Subs. by Act 9 of 1999, s. 2.',
    '     2. Rule 2.—Text two.',
    '                         STATE AMENDMENT',
    'Testland.—',
    '     2A. Local rule.—Not central text.',
    '     1[3.  Rule 3.—Text three.',
    '     2[3A Inserted rule.—Text three A.',
    '     14. Rule 4.—Text four.',
    ...Array.from({ length: 18 }, (_, i) => `     ${i + 5}. Rule ${i + 5}.—Text ${i + 5}.`),
  ].join('\n');
  const r = parseAct(raw);
  const text = (s: string) => r.sections.find((x) => x.section === s)?.text;

  it('starts at the preamble, keeps only sections listed in the arrangement, drops footnotes', () => {
    expect(r.sections.map((s) => s.section)).toEqual([
      '1',
      '2',
      '3',
      '3A',
      '4',
      ...Array.from({ length: 18 }, (_, i) => String(i + 5)),
    ]);
    expect(text('1')).toBe('Text one.');
    expect(text('2')).toBe('Text two.');
    expect(text('3A')).toBe('Text three A.');
    expect(text('4')).toBe('Text four.');
  });
});

describe('citations and mapping CSV', () => {
  it('reads common citation forms', () => {
    expect(parseCitation('BNS 303(2)')).toEqual({ act: 'BNS', section: '303', subsection: '2' });
    expect(parseCitation('s. 65B IEA')).toEqual({ act: 'IEA', section: '65B', subsection: null });
    expect(parseCitation('§173 BNSS')).toEqual({ act: 'BNSS', section: '173', subsection: null });
    expect(parseCitation('IPC302')).toEqual({ act: 'IPC', section: '302', subsection: null });
    expect(parseCitation('theft of a phone')).toBeNull();
  });

  it('parses the registered mapping table format', () => {
    const r = parseMappingCsv(
      'fromAct,fromSection,toAct,toSection,note\nTEST,1,TEST2,9,"renumbered, same text"\nTEST,2,,,\n',
    );
    expect(r.rows).toEqual([
      {
        fromAct: 'TEST',
        fromSection: '1',
        toAct: 'TEST2',
        toSection: '9',
        note: 'renumbered, same text',
      },
    ]);
    expect(r.warnings).toHaveLength(1);
  });
});
