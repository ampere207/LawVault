import { getListCasesQueryKey, useCreateCase } from '@lawvault/api-client-ts';
import { CreateCaseBody } from '@lawvault/api-client-ts/zod';
import { zodResolver } from '@hookform/resolvers/zod';
import { useQueryClient } from '@tanstack/react-query';
import { useNavigate } from '@tanstack/react-router';
import { FolderPlus } from 'lucide-react';
import { useState } from 'react';
import { useForm } from 'react-hook-form';
import { z } from 'zod';
import { Button } from '@/components/ui/button';
import { Dialog, DialogContent, DialogTrigger } from '@/components/ui/dialog';
import { Input, Label } from '@/components/ui/input';
import { errorMessage } from '@/features/auth/errors';
import { SENSITIVITY } from './labels';

// The generated request schema, with offence sections typed as one comma-separated line.
const FormSchema = CreateCaseBody.omit({ offenceSections: true }).extend({
  offences: z.string().max(2000),
});
type FormIn = z.input<typeof FormSchema>;
type FormOut = z.output<typeof FormSchema>;

const EMPTY: FormIn = {
  title: '',
  policeStation: '',
  firNumber: '',
  description: '',
  offences: '',
  sensitivity: 'NORMAL',
};

const select =
  'h-11 rounded-input border border-line-strong bg-bg-sunken px-3 text-body text-text-primary focus-visible:border-brand-brass focus-visible:ring-2 focus-visible:ring-brand-brass/40 focus-visible:outline-none';

export function CreateCaseDialog() {
  const queryClient = useQueryClient();
  const navigate = useNavigate();
  const [open, setOpen] = useState(false);
  const [idempotencyKey, setIdempotencyKey] = useState(() => crypto.randomUUID());
  const [error, setError] = useState<string | null>(null);
  const create = useCreateCase({ request: { headers: { 'Idempotency-Key': idempotencyKey } } });
  const form = useForm<FormIn, unknown, FormOut>({
    resolver: zodResolver(FormSchema),
    defaultValues: EMPTY,
  });
  const errors = form.formState.errors;

  const onOpenChange = (next: boolean) => {
    if (create.isPending) return;
    if (next) {
      form.reset(EMPTY);
      setError(null);
      setIdempotencyKey(crypto.randomUUID());
    }
    setOpen(next);
  };

  const submit = form.handleSubmit(async ({ offences, firNumber, description, ...rest }) => {
    setError(null);
    try {
      const created = await create.mutateAsync({
        data: {
          ...rest,
          ...(firNumber?.trim() ? { firNumber } : {}),
          ...(description?.trim() ? { description } : {}),
          offenceSections: offences
            .split(',')
            .map((s) => s.trim())
            .filter(Boolean),
        },
      });
      await queryClient.invalidateQueries({ queryKey: getListCasesQueryKey() });
      setOpen(false);
      await navigate({ to: '/cases/$caseId', params: { caseId: created.id } });
    } catch (e) {
      setError(errorMessage(e));
    }
  });

  const text = (name: 'title' | 'policeStation' | 'firNumber', label: string, hint: string) => (
    <div className="flex flex-col gap-1.5">
      <Label htmlFor={`cc-${name}`}>{label}</Label>
      <Input
        id={`cc-${name}`}
        aria-invalid={!!errors[name]}
        aria-describedby={errors[name] ? `cc-${name}-error` : undefined}
        {...form.register(name)}
      />
      {errors[name] && (
        <span id={`cc-${name}-error`} className="text-caption text-state-mismatch">
          {hint}
        </span>
      )}
    </div>
  );

  return (
    <Dialog open={open} onOpenChange={onOpenChange}>
      <DialogTrigger asChild>
        <Button>
          <FolderPlus aria-hidden /> New case
        </Button>
      </DialogTrigger>
      <DialogContent
        title="Open a case"
        description="You become the case lead and can add members afterwards."
        footer={
          <>
            <Button variant="ghost" onClick={() => onOpenChange(false)} disabled={create.isPending}>
              Cancel
            </Button>
            <Button type="submit" form="create-case" disabled={create.isPending}>
              {create.isPending ? 'Opening…' : 'Open case'}
            </Button>
          </>
        }
      >
        <form
          id="create-case"
          className="flex flex-col gap-4"
          onSubmit={(e) => void submit(e)}
          noValidate
        >
          {error && (
            <p
              role="alert"
              className="rounded-input border border-state-mismatch px-3 py-2 text-body-s"
            >
              {error}
            </p>
          )}
          {text('title', 'Title', 'Enter a title (up to 200 characters).')}
          {text('policeStation', 'Police station', 'Enter the police station.')}
          {text('firNumber', 'FIR number (optional)', 'Up to 64 characters.')}
          <div className="flex flex-col gap-1.5">
            <Label htmlFor="cc-offences">Offence sections (optional)</Label>
            <Input
              id="cc-offences"
              placeholder="e.g. BNS 303(2), BNS 331(4)"
              {...form.register('offences')}
            />
            <span className="text-caption text-text-secondary">
              As written on the FIR, separated by commas. Not checked against the legal corpus yet.
            </span>
          </div>
          <div className="flex flex-col gap-1.5">
            <Label htmlFor="cc-description">Description (optional)</Label>
            <textarea
              id="cc-description"
              rows={3}
              className="rounded-input border border-line-strong bg-bg-sunken px-3 py-2 text-body text-text-primary focus-visible:border-brand-brass focus-visible:ring-2 focus-visible:ring-brand-brass/40 focus-visible:outline-none"
              {...form.register('description')}
            />
          </div>
          <div className="flex flex-col gap-1.5">
            <Label htmlFor="cc-sensitivity">Sensitivity</Label>
            <select id="cc-sensitivity" className={select} {...form.register('sensitivity')}>
              {(['NORMAL', 'RESTRICTED', 'SEALED'] as const).map((s) => (
                <option key={s} value={s}>
                  {SENSITIVITY[s]}
                </option>
              ))}
            </select>
          </div>
        </form>
      </DialogContent>
    </Dialog>
  );
}
