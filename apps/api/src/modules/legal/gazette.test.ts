import { describe, expect, it } from 'vitest';
import { normalizeGazette, unglue } from './gazette';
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

describe('glued and split margin notes (synthetic, not law)', () => {
  // Right-margin page where pypdf closed the gap before some note words, as in the Gazette prints.
  const page = [
    pad('', '6.     A tester may record every result of a test run in a register', 'Record of'),
    pad('', 'kept for the purpose, and shall keep the register open to the'),
    pad('', 'inspection of any tester who asks for itresults'),
    pad('', 'of a test run.', 'register.'),
    pad('', '7. A register shall be kept in the record room and the record', 'Audio-'),
    pad('', 'room shall be kept locked, and a tester shall,video'),
    pad('', 'keep the room locked.', 'register room.'),
    // Words used elsewhere in the Act, so the vocabulary knows them.
    pad('', 'It results in a video of it, and the results are kept.'),
  ].join('\n');
  const single = pad('', '8. (1) A test may be held in any', 'Holding.') + '\n' + pad('', 'room—');
  const g = normalizeGazette([page, single].join('\n\f'));
  const r = parseAct(g.text);
  const title = (n: string) => r.sections.find((s) => s.section === n)?.title;
  const text = (n: string) =>
    r.sections
      .filter((s) => s.section === n)
      .map((s) => s.text)
      .join(' ')
      .replace(/\s+/g, ' ');

  it('splits a lowercase glued note word only into two words found elsewhere in the Act', () => {
    expect(title('6')).toBe('Record of results register');
    expect(text('6')).toContain('who asks for it of a test run.');
    expect(text('6')).not.toMatch(/itresults|results/);
  });

  it('splits at punctuation, joins a hyphenated compound, and ignores the gap after a section number', () => {
    expect(title('7')).toBe('Audio-video register room');
    expect(text('7')).toContain('a tester shall, keep the room locked.');
  });

  it('reads the note on a page with a single note beside a section start', () => {
    expect(title('8')).toBe('Holding');
    expect(text('8')).toBe('(1) A test may be held in any room—');
  });
});

describe('unglue', () => {
  const vocab = new Map([
    ['the', 9],
    ['signature', 3],
    ['there', 2],
    ['whereas', 1],
    ['where', 4],
    ['as', 6],
    ['ture', 1],
  ]);
  it('splits when exactly one split yields two words of the Act', () => {
    expect(unglue('thesignature.', vocab)).toEqual(['the', 'signature.']);
    expect(unglue('proved,admissibility', vocab)).toEqual(['proved,', 'admissibility']);
  });
  it('leaves real words, unknown halves and short tokens alone', () => {
    expect(unglue('whereas', new Map([...vocab, ['whereas', 3]]))).toBeNull();
    expect(unglue('thexyz', vocab)).toBeNull();
    expect(unglue('then', vocab)).toBeNull();
  });
});
