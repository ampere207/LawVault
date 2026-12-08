export type Child = Node | string | null | false | undefined;

/** Tiny element builder: text only goes through textContent, never HTML. */
export function h(
  tag: string,
  attrs: Record<string, string> = {},
  ...children: Child[]
): HTMLElement {
  const el = document.createElement(tag);
  for (const [k, v] of Object.entries(attrs)) el.setAttribute(k, v);
  for (const c of children) if (c) el.append(c);
  return el;
}

export function result(kind: 'ok' | 'bad' | 'wait' | 'off', title: string, body: string) {
  return h(
    'section',
    { class: `result ${kind}`, role: kind === 'bad' ? 'alert' : 'status' },
    h('h2', {}, title),
    h('p', {}, body),
  );
}
