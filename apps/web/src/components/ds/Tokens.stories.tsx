import type { Meta, StoryObj } from '@storybook/react-vite';
import { tokens } from '@lawvault/design-tokens';

const meta: Meta = { title: 'Foundations/Tokens', parameters: { layout: 'fullscreen' } };
export default meta;

function Swatches() {
  const groups = tokens.color.dark;
  return (
    <div className="flex flex-col gap-8 p-6">
      {Object.entries(groups).map(([group, entries]) => (
        <section key={group} className="flex flex-col gap-3">
          <h2 className="font-display text-title capitalize">{group}</h2>
          <div className="grid grid-cols-[repeat(auto-fill,minmax(168px,1fr))] gap-3">
            {Object.keys(entries).map((name) => {
              const v = `--lv-color-${group}-${name.replace(/([a-z])([A-Z])/g, '$1-$2').toLowerCase()}`;
              return (
                <div
                  key={name}
                  className="raised flex flex-col overflow-hidden rounded-card border border-line-subtle"
                >
                  <div
                    className="h-16 border-b border-line-subtle"
                    style={{ background: `var(${v})` }}
                  />
                  <div className="flex flex-col gap-0.5 p-3">
                    <span className="text-body-s font-medium">
                      {group}.{name}
                    </span>
                    <span className="font-mono text-caption text-text-secondary">{v}</span>
                  </div>
                </div>
              );
            })}
          </div>
        </section>
      ))}
    </div>
  );
}

function TypeScale() {
  const sample: Record<string, string> = {
    'display-xl': 'Evidence, sealed at the source',
    'display-l': 'Hit-and-run, Hunsur Road',
    title: 'Chain of custody',
    heading: 'Integrity summary',
    body: 'Registered on the ledger with matching SHA-256 at 14:03:22 IST.',
    'body-s': 'Device time is a claim, not proof.',
    caption: 'LEDGER · ±0 s',
    mono: '9f3a6b0c2d41e8f7…c4d3c21e',
  };
  return (
    <div className="flex flex-col gap-5 p-6">
      {Object.entries(tokens.type).map(([name, s]) => (
        <div
          key={name}
          className="grid grid-cols-[160px_1fr] items-baseline gap-6 border-b border-line-subtle pb-4"
        >
          <span className="font-mono text-caption text-text-secondary">
            {name} · {s.size}/{s.line}
          </span>
          <span
            className={`text-${name} ${s.font === 'display' ? 'font-display' : s.font === 'mono' ? 'font-mono' : 'font-ui'}`}
          >
            {sample[name]}
          </span>
        </div>
      ))}
    </div>
  );
}

export const Colours: StoryObj = { render: () => <Swatches /> };
export const Typography: StoryObj = { render: () => <TypeScale /> };
