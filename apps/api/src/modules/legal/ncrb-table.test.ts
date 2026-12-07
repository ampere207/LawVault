import { describe, expect, it } from 'vitest';
import { parseNcrbSectionTable } from './ncrb-table';

// SYNTHETIC TEST TABLE — NOT LAW. Same shape as an NCRB Sankalan section table, act names included so the
// header is recognised; every section number and title is made up.
const row = (left: string, right: string[], id?: string) =>
  `<tr><td${id ? ` id="${id}"` : ''}>${left}</td><td>${right.map((r) => `<p><span>${r}</span></p>`).join('')}</td></tr>`;

const html = `<table>
${row('Bharatiya Nyaya Sanhita, 2023 --&gt;', ['Indian Penal Code, 1860 --&gt;'])}
${row('CHAPTER I – PRELIMINARY', ['CHAPTER I – INTRODUCTION'])}
${row('1. Test title. 1(1)', ['7. Old title.'], '1')}
${row('1(2)', ['New Sub-Section'], '1.2')}
${row('1(3)', ['8A(2)', 'Explanation to 9B', '12-I. Hyphenated.'], '1.3')}
${row('2. Another.', ['10. One.', '11. Two.', '10. One.'], '2')}
${row('3. Fresh.', ['New Section'], '3')}
</table>
<table>${row('7. Old title.', ['1. Test title.'])}</table>`;

describe('parseNcrbSectionTable (synthetic, not law)', () => {
  it('maps every old reference to its new section, once, with sub-section notes', () => {
    const r = parseNcrbSectionTable(html);
    expect(r.warnings).toEqual([]);
    expect(r.rows).toEqual([
      { fromAct: 'IPC', fromSection: '7', toAct: 'BNS', toSection: '1', note: null },
      {
        fromAct: 'IPC',
        fromSection: '8A',
        toAct: 'BNS',
        toSection: '1',
        note: 'BNS 1(3); from IPC 8A(2)',
      },
      {
        fromAct: 'IPC',
        fromSection: '9B',
        toAct: 'BNS',
        toSection: '1',
        note: 'BNS 1(3); from IPC Explanation to 9B',
      },
      { fromAct: 'IPC', fromSection: '12I', toAct: 'BNS', toSection: '1', note: 'BNS 1(3)' },
      { fromAct: 'IPC', fromSection: '10', toAct: 'BNS', toSection: '2', note: null },
      { fromAct: 'IPC', fromSection: '11', toAct: 'BNS', toSection: '2', note: null },
    ]);
  });

  it('warns when the header naming both Acts is missing', () => {
    expect(parseNcrbSectionTable('<table></table>').warnings).toEqual([
      'Table header naming both Acts not found.',
    ]);
  });
});
