// Gazette of India print of an Act (registry `layout: gazette`). Section titles are marginal notes beside the
// section number: left column on odd pages, right column on even pages. Act citations ("1 of 1872.") sit in
// the same margin. This rewrites each section's first line as "N. Title.—text" so parseAct can read it, and
// drops page headers and the masthead. Input: pdftext output, pages separated by \f; a page that pypdf could
// read only in plain mode starts with PLAIN_PAGE.
import { BODY_END, PLAIN_PAGE } from './parse';

const START = /^(\d{1,3})([A-Z]{0,3})\.\s+(\S.*)$/;
const CITATION = /^\d{1,3}\s+of\s+\d{4}\.?$/;
// An Act citation in the right margin ("23 of 1940.") is dropped first, so it is not taken for a note column.
const RIGHT_CITATION = /\s{4,}\d{1,3}\s+of\s+\d{4}\.?\s*$/;
const NOISE = [
  /THE GAZETTE OF INDIA EXTRAORDINARY/,
  /^\s*\d{1,3}\s*$/, // page number
  /^\s*PART\s+[IVX]+\s*$/, // Part headings of the Act (chapters carry the structure)
  /CG-DL-E-\d/,
  /[ऀ-ॿ]/, // Devanagari masthead line; the English Act text has none
];
// Masthead of an Extraordinary issue on the first page, read in plain mode: from the Hindi "Extraordinary"
// (legacy-font text "vlk/kkj.k") or "EXTRAORDINARY" to "… published for general information:—".
const MASTHEAD_FROM = /^(vlk\/kkj\.k|EXTRAORDINARY)$/;
const MASTHEAD_TO = /published for general information/;
const MAX_GAP = 6;
const SHORT = 24; // plain-mode pages: marginal-note lines are short

export function normalizeGazette(raw: string): { text: string; warnings: string[] } {
  const warnings: string[] = [];
  const out: string[] = [];
  let open: { at: number; head: string; rest: string; note: string[]; done: boolean } | null = null;
  let last = 0;

  const close = () => {
    if (!open) return;
    const note = open.note.join(' ').replace(/\s+/g, ' ').replace(/\.$/, '').trim();
    if (note) out[open.at] = `${open.head}. ${note}.—${open.rest}`;
    else warnings.push(`Section ${open.head}: no marginal note found.`);
    open = null;
  };
  const addNote = (frag: string) => {
    const f = frag.trim();
    if (!f || CITATION.test(f) || !open || open.done) return;
    open.note.push(f);
    if (f.endsWith('.')) open.done = true;
  };
  const noteOpen = () => !!open && !(open as { done: boolean }).done;
  let ended = false; // after THE SCHEDULE nothing opens a section
  const addBody = (line: string) => {
    if (BODY_END.test(line)) ended = true;
    const m = ended ? null : START.exec(line.trim());
    if (m?.[1] && m[3] !== undefined) {
      const n = Number(m[1]);
      if (n > last && n <= last + MAX_GAP) {
        close();
        open = { at: out.length, head: `${m[1]}${m[2] ?? ''}`, rest: m[3], note: [], done: false };
        last = n;
      }
    }
    out.push(line);
  };

  for (const page of raw.replace(/\r\n?/g, '\n').split('\f')) {
    const lines = page
      .split('\n')
      .filter((l) => !NOISE.some((re) => re.test(l)))
      .map((l) => l.replace(RIGHT_CITATION, ''));
    if (lines.find((l) => l.trim())?.trim() === PLAIN_PAGE) {
      let masthead = false;
      const kept: string[] = [];
      for (const l of lines) {
        const t = l.trim();
        if (t === PLAIN_PAGE) continue;
        if (MASTHEAD_FROM.test(t)) masthead = true;
        if (masthead) {
          if (MASTHEAD_TO.test(t)) masthead = false;
          continue;
        }
        kept.push(l);
      }
      // Plain mode prints a note after the body as a run of short lines ending in a full stop; a short body
      // line ("(b) to the tribal areas,") is followed by a long one instead.
      const short = (t: string) => !!t && t.length <= SHORT && !START.test(t);
      for (let i = 0; i < kept.length; i++) {
        const t = (kept[i] ?? '').trim();
        let j = i;
        while (j < kept.length && short((kept[j] ?? '').trim())) j++;
        const run = kept.slice(i, j).map((x) => x.trim());
        // A short last body line ("the notification.") can precede the note: the note starts after it.
        const from = run.slice(0, -1).findLastIndex((f) => f.endsWith('.')) + 1;
        if (noteOpen() && run.length > 0 && from === 0 && run.at(-1)?.endsWith('.')) {
          for (const f of run) addNote(f);
          i = j - 1;
        } else addBody(kept[i] ?? t);
      }
      continue;
    }
    // A page has its notes either on the right (text after a wide gap, far right) or on the left (text at
    // column 0, before the body column). Layout mode keeps columns per page, so cut each page at its most
    // common margin column; a note glued to the body ("inconsistentFacts bearing") is still cut there.
    const gaps = (l: string) => [...l.matchAll(/\S(\s{4,})(?=\S)/g)];
    const rightCols: number[] = [];
    for (const l of lines) {
      const g = gaps(l);
      if (g.length !== 1 || !g[0]) continue;
      const col = (g[0].index ?? 0) + 1 + (g[0][1]?.length ?? 0);
      if (col >= 100) rightCols.push(col);
    }
    // Only lines with a single wide gap count (justified lines have several); notes line up in one column.
    const rc = mode(rightCols);
    const near = rightCols.filter((c) => Math.abs(c - rc) <= 2);
    const right = near.length >= 2 ? Math.min(...near) : Infinity;
    for (const l of lines) {
      let body = l;
      let rightNote = '';
      let leftNote = '';
      const cite = /^(\d{1,3}\s+of\s+\d{4}\.?)\s{2,}/.exec(body);
      if (cite) body = ' '.repeat(cite[0].length) + body.slice(cite[0].length);
      if (right !== Infinity) {
        // Cut at the margin column only if the text before it is ordinary prose; a justified line (wide
        // gaps inside) is body text that merely reaches the margin column.
        if (body.length > right && gaps(body.slice(0, right).trimEnd()).length === 0) {
          rightNote = body.slice(right);
          body = body.slice(0, right);
        } else if (body.length <= right) {
          // pypdf sometimes pulls a glued note left of its column: "…are inconsistentFacts bearing".
          const glued = /[a-z]([A-Z]\S*(?: \S+){0,3})$/.exec(body.trimEnd());
          if (glued?.[1] && glued[1].length <= 25) {
            rightNote = glued[1];
            body = body.slice(0, glued.index + 1);
          }
        }
      } else if (/^\S/.test(body)) {
        // Left note: short words at column 0 up to a wide gap. Layout mode also starts some body lines at
        // column 0, so a note is taken only at a section start or while the open note is unfinished.
        const m = /^(\S+(?: \S+)*?)(\s{2,}|$)/.exec(body);
        const isStart = START.test(body.slice(m?.[0].length ?? 0).trim());
        if (m?.[1] && m[1].length <= 20 && (isStart || noteOpen())) {
          leftNote = m[1];
          body = ' '.repeat(m[0].length) + body.slice(m[0].length);
        }
      }
      if (body.trim()) addBody(body.trimEnd());
      else out.push('');
      addNote(leftNote);
      addNote(rightNote);
    }
  }
  close();
  return { text: out.join('\n'), warnings };
}

function mode(xs: number[]): number {
  const n = new Map<number, number>();
  for (const x of xs) n.set(x, (n.get(x) ?? 0) + 1);
  let best = 0;
  let count = 0;
  for (const [x, c] of n) if (c > count || (c === count && x < best)) [best, count] = [x, c];
  return best;
}
