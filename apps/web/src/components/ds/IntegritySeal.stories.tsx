import type { Meta, StoryObj } from '@storybook/react-vite';
import { useState } from 'react';
import { Button } from '@/components/ui/button';
import type { IntegrityState } from '@/lib/domain';
import { IntegritySeal, INTEGRITY_LABEL } from './IntegritySeal';

const STATES: IntegrityState[] = ['VERIFIED', 'PENDING', 'MISMATCH', 'UNAVAILABLE', 'UNVERIFIED'];

const meta: Meta<typeof IntegritySeal> = {
  title: 'Signature/IntegritySeal',
  component: IntegritySeal,
  args: { state: 'VERIFIED', size: 'lg', withLabel: true },
  argTypes: { state: { control: 'inline-radio', options: STATES } },
};
export default meta;
type Story = StoryObj<typeof IntegritySeal>;

export const Playground: Story = {};

export const AllStates: Story = {
  render: () => (
    <div className="grid grid-cols-5 gap-6">
      {STATES.map((s) => (
        <figure
          key={s}
          className="raised flex flex-col items-center gap-3 rounded-card border border-line-subtle p-5 text-center"
        >
          <IntegritySeal state={s} size="xl" />
          <figcaption className="flex flex-col gap-0.5">
            <span className="text-body-s font-semibold">{s}</span>
            <span className="text-caption text-text-secondary">{INTEGRITY_LABEL[s]}</span>
          </figcaption>
        </figure>
      ))}
    </div>
  ),
};

export const Sizes: Story = {
  render: () => (
    <div className="flex items-end gap-6">
      {(['sm', 'md', 'lg', 'xl'] as const).map((sz) => (
        <IntegritySeal key={sz} state="VERIFIED" size={sz} />
      ))}
    </div>
  ),
};

function StampDemo() {
  const [n, setN] = useState(0);
  return (
    <div className="flex flex-col items-start gap-6">
      <IntegritySeal key={n} state="VERIFIED" size="xl" stamp withLabel />
      <Button variant="secondary" onClick={() => setN((x) => x + 1)}>
        Replay stamp
      </Button>
      <p className="max-w-md text-body-s text-text-secondary">
        600 ms stamp on first verification. With reduced motion it only fades in. “Verified” means
        the bytes are unchanged since registration — not that the content is truthful.
      </p>
    </div>
  );
}
export const StampAnimation: Story = { render: () => <StampDemo /> };
