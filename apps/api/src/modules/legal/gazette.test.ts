import { describe, expect, it } from 'vitest';
import { normalizeGazette } from './gazette';
import { parseAct, PLAIN_PAGE } from './parse';

// SYNTHETIC TEST TEXT — NOT LAW. Mimics pypdf layout output of a Gazette of India print.
const pad = (left: string, body: string, right = '') =>
  `${left.padEnd(18)}${body}`.padEnd(110) + right;

const plainPage = [
  PLAIN_PAGE,
  'THE TEST ACT',
  'BE it enacted by Parliament as follows:—',
  'CHAPTER I',
  'PRELIMINARY',
  '1. (1) This Act may be called the Test Act.',
  '(2) It applies everywhere in the test.',
  'Short title',
  'and extent.',
  'vlk/kkj.k',
  'EXTRAORDINARY',
  'PUBLISHED BY AUTHORITY',
  'The following Act of Parliament is hereby published for general information:—',
].join('\n');

const leftPage = [
  '                     THE GAZETTE OF INDIA EXTRAORDINARY                 3',
  pad('', '(3) It comes into force on a test date.'),
  pad('Meaning of', '2. In this Act a rule means a test rule.'),
  pad('words.', 'Words not defined have their ordinary meaning.'),
  pad('9 of 1999.', 'The Old Test Act applies to the rest.'),
].join('\n');

const rightPage = [
  pad('', '3.   Every test shall be fair and', 'Fair'),
  pad('', 'open to all.', 'tests.'),
  pad(
    '',
    'for      a      justified      line      that      reaches      the      margin      column',
  ),
  pad('', '4.  A rule which is unclear is void and a rule that is clearUnclear rules'),
  pad('', 'is enforced.', 'void.'),
  '                    THE SCHEDULE',
  pad('', '5. Not a section.'),
].join('\n');

describe('normalizeGazette (synthetic, not law)', () => {
  const g = normalizeGazette([plainPage, leftPage, rightPage].join('\n\f'));
  const r = parseAct(g.text);
  const by = (n: string) => r.sections.filter((s) => s.section === n);

  it('reads titles from left, right and plain-page margin notes', () => {
    expect(g.warnings).toEqual([]);
    expect([...new Set(r.sections.map((s) => `${s.section} ${s.title}`))]).toEqual([
      '1 Short title and extent',
      '2 Meaning of words',
      '3 Fair tests',
      '4 Unclear rules void',
    ]);
  });

  it('keeps every body word and drops masthead, page headers and margin citations', () => {
    const all = r.sections.map((s) => s.text).join(' ');
    expect(all).toContain('(1) This Act may be called the Test Act. (2) It applies');
    expect(all).toContain('(3) It comes into force on a test date.');
    expect(all).not.toMatch(/EXTRAORDINARY|GAZETTE|9 of 1999|PUBLISHED/);
    expect(by('2')[0]?.text).toBe(
      'In this Act a rule means a test rule. Words not defined have their ordinary meaning. The Old Test Act applies to the rest.',
    );
    expect(by('3')[0]?.text.replace(/\s+/g, ' ')).toContain(
      'fair and open to all. for a justified line that reaches the margin column',
    );
    expect(by('4')[0]?.text).toBe(
      'A rule which is unclear is void and a rule that is clear is enforced.',
    );
    expect(by('5')).toEqual([]);
  });
});
