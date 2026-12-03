import { X } from 'lucide-react';
import { Dialog as D } from 'radix-ui';
import type { ComponentProps, ReactNode } from 'react';
import { cn } from '@/lib/cn';

export const Dialog = D.Root;
export const DialogTrigger = D.Trigger;
export const DialogClose = D.Close;

/** The visible panel: title, optional description, body and footer. Used by DialogContent and by stories. */
export function DialogPanel({
  title,
  description,
  children,
  footer,
  className,
  titleAs: Title = 'h2',
  descriptionAs: Description = 'p',
  closeSlot,
}: {
  title: ReactNode;
  description?: ReactNode;
  children?: ReactNode;
  footer?: ReactNode;
  className?: string;
  titleAs?: typeof D.Title | 'h2';
  descriptionAs?: typeof D.Description | 'p';
  closeSlot?: ReactNode;
}) {
  return (
    <div
      className={cn(
        'overlay relative flex w-full max-w-lg flex-col gap-5 rounded-card border border-line-subtle p-6 text-text-primary',
        className,
      )}
    >
      <div className="flex flex-col gap-1.5 pr-8">
        <Title className="font-display text-title text-text-primary">{title}</Title>
        {description && (
          <Description className="text-body-s text-text-secondary">{description}</Description>
        )}
      </div>
      {children}
      {footer && (
        <div className="flex justify-end gap-2 border-t border-line-subtle pt-4">{footer}</div>
      )}
      {closeSlot}
    </div>
  );
}

export function DialogContent({
  title,
  description,
  footer,
  children,
  className,
  ...props
}: Omit<ComponentProps<typeof D.Content>, 'title'> & {
  title: ReactNode;
  description?: ReactNode;
  footer?: ReactNode;
}) {
  return (
    <D.Portal>
      <D.Overlay className="fixed inset-0 z-40 bg-black/55 backdrop-blur-[2px]" />
      <D.Content
        className="fixed inset-0 z-50 flex items-center justify-center p-6 outline-none"
        {...(description ? {} : { 'aria-describedby': undefined })}
        {...props}
      >
        <DialogPanel
          title={title}
          description={description}
          footer={footer}
          className={cn('max-h-[90vh] overflow-y-auto', className)}
          titleAs={D.Title}
          descriptionAs={D.Description}
          closeSlot={
            <D.Close
              aria-label="Close"
              className="absolute top-4 right-4 flex size-8 items-center justify-center rounded-input text-text-secondary hover:bg-bg-raised hover:text-text-primary [&_svg]:size-4"
            >
              <X aria-hidden />
            </D.Close>
          }
        >
          {children}
        </DialogPanel>
      </D.Content>
    </D.Portal>
  );
}
