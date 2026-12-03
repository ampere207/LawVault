import { cva, type VariantProps } from 'class-variance-authority';
import { Slot } from 'radix-ui';
import type { ComponentProps } from 'react';
import { cn } from '@/lib/cn';

export const buttonVariants = cva(
  'inline-flex items-center justify-center gap-2 whitespace-nowrap rounded-input font-ui font-medium select-none ' +
    'transition-[background-color,border-color,color,box-shadow] duration-(--lv-duration-micro) ease-out ' +
    'disabled:pointer-events-none disabled:opacity-45 [&_svg]:size-4 [&_svg]:shrink-0',
  {
    variants: {
      variant: {
        primary:
          'bg-brand-brass text-on-brass hover:bg-brand-brass-soft shadow-[inset_0_1px_0_var(--lv-color-elevation-highlight)]',
        secondary: 'raised border border-line-strong text-text-primary hover:border-brand-brass',
        ghost: 'text-text-secondary hover:text-text-primary hover:bg-bg-overlay',
        danger: 'border border-state-mismatch text-text-primary hover:bg-bg-overlay',
      },
      size: {
        sm: 'h-8 px-3 text-body-s',
        md: 'h-10 px-4 text-body',
        lg: 'h-12 px-5 text-body',
        icon: 'size-9',
      },
    },
    defaultVariants: { variant: 'primary', size: 'md' },
  },
);

export interface ButtonProps extends ComponentProps<'button'>, VariantProps<typeof buttonVariants> {
  asChild?: boolean;
}

export function Button({ className, variant, size, asChild, ...props }: ButtonProps) {
  const Comp = asChild ? Slot.Root : 'button';
  return <Comp className={cn(buttonVariants({ variant, size }), className)} {...props} />;
}
