import type { Meta, StoryObj } from '@storybook/react-vite';
import { Button } from './button';
import { Dialog, DialogContent, DialogPanel, DialogTrigger } from './dialog';
import { Input, Label } from './input';

const meta: Meta<typeof DialogPanel> = {
  title: 'Primitives/Dialog',
  component: DialogPanel,
  args: {
    title: 'Create user',
    description: 'The user signs in with this password once, then sets up their authenticator app.',
  },
};
export default meta;
type Story = StoryObj<typeof DialogPanel>;

/** The panel as it renders inside the modal (shown inline so it can be screenshotted). */
export const Panel: Story = {
  render: (a) => (
    <DialogPanel
      {...a}
      footer={
        <>
          <Button variant="ghost">Cancel</Button>
          <Button>Create user</Button>
        </>
      }
    >
      <div className="flex flex-col gap-1.5">
        <Label htmlFor="story-name">Full name</Label>
        <Input id="story-name" defaultValue="Meera Iyer" />
      </div>
    </DialogPanel>
  ),
};

export const Interactive: Story = {
  render: (a) => (
    <Dialog>
      <DialogTrigger asChild>
        <Button variant="secondary">Open dialog</Button>
      </DialogTrigger>
      <DialogContent title={a.title} description={a.description}>
        <p className="text-body-s text-text-secondary">
          Press Escape or the close button to dismiss.
        </p>
      </DialogContent>
    </Dialog>
  ),
};
