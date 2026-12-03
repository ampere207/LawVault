import {
  getAdminListUsersQueryKey,
  OrgCode,
  Role,
  useAdminCreateUser,
} from '@lawvault/api-client-ts';
import { AdminCreateUserBody } from '@lawvault/api-client-ts/zod';
import { zodResolver } from '@hookform/resolvers/zod';
import { useQueryClient } from '@tanstack/react-query';
import { UserPlus } from 'lucide-react';
import { useState } from 'react';
import { useForm } from 'react-hook-form';
import type { z } from 'zod';
import { Button } from '@/components/ui/button';
import { Dialog, DialogContent, DialogTrigger } from '@/components/ui/dialog';
import { Input, Label } from '@/components/ui/input';
import { errorMessage } from '@/features/auth/errors';
import { ORG_LABEL, ROLE_LABEL } from './labels';

type Form = z.infer<typeof AdminCreateUserBody>;
type TextField = 'username' | 'name' | 'email' | 'password';

const FIELD_HINT: Record<TextField | 'roles', string> = {
  username:
    '3–64 characters: lowercase letters, digits, dot, dash or underscore; starts with a letter.',
  name: '2–120 characters.',
  email: 'Enter a valid email address.',
  roles: 'Choose at least one role.',
  password: 'At least 12 characters.',
};

const EMPTY: Form = { username: '', name: '', email: '', org: 'POLICE', roles: [], password: '' };

export function CreateUserDialog() {
  const queryClient = useQueryClient();
  const [open, setOpen] = useState(false);
  // One key per dialog opening: a retried submit after a timeout cannot create the user twice.
  const [idempotencyKey, setIdempotencyKey] = useState(() => crypto.randomUUID());
  const [error, setError] = useState<string | null>(null);
  const create = useAdminCreateUser({
    request: { headers: { 'Idempotency-Key': idempotencyKey } },
  });
  const form = useForm<Form>({ resolver: zodResolver(AdminCreateUserBody), defaultValues: EMPTY });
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

  const submit = form.handleSubmit(async (data) => {
    setError(null);
    try {
      await create.mutateAsync({ data });
      await queryClient.invalidateQueries({ queryKey: getAdminListUsersQueryKey() });
      setOpen(false);
    } catch (e) {
      setError(errorMessage(e));
    }
  });

  const field = (name: TextField, label: string, type = 'text', autoComplete = 'off') => (
    <div className="flex flex-col gap-1.5">
      <Label htmlFor={`cu-${name}`}>{label}</Label>
      <Input
        id={`cu-${name}`}
        type={type}
        autoComplete={autoComplete}
        aria-invalid={!!errors[name]}
        aria-describedby={errors[name] ? `cu-${name}-error` : undefined}
        className={name === 'username' ? 'font-mono' : undefined}
        {...form.register(name)}
      />
      {errors[name] && (
        <span id={`cu-${name}-error`} className="text-caption text-state-mismatch">
          {FIELD_HINT[name]}
        </span>
      )}
    </div>
  );

  return (
    <Dialog open={open} onOpenChange={onOpenChange}>
      <DialogTrigger asChild>
        <Button>
          <UserPlus aria-hidden /> Create user
        </Button>
      </DialogTrigger>
      <DialogContent
        title="Create user"
        description="Share the initial password with the user out of band. They set up their authenticator app on first sign-in."
        footer={
          <>
            <Button variant="ghost" onClick={() => onOpenChange(false)} disabled={create.isPending}>
              Cancel
            </Button>
            <Button type="submit" form="create-user" disabled={create.isPending}>
              {create.isPending ? 'Creating…' : 'Create user'}
            </Button>
          </>
        }
      >
        <form
          id="create-user"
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
          {field('name', 'Full name')}
          {field('username', 'Username')}
          {field('email', 'Email', 'email')}
          <div className="flex flex-col gap-1.5">
            <Label htmlFor="cu-org">Organisation</Label>
            <select
              id="cu-org"
              className="h-11 rounded-input border border-line-strong bg-bg-sunken px-3 text-body text-text-primary focus-visible:border-brand-brass focus-visible:ring-2 focus-visible:ring-brand-brass/40 focus-visible:outline-none"
              {...form.register('org')}
            >
              {Object.values(OrgCode).map((o) => (
                <option key={o} value={o}>
                  {ORG_LABEL[o]}
                </option>
              ))}
            </select>
          </div>
          <fieldset
            className="flex flex-col gap-2"
            aria-describedby={errors.roles ? 'cu-roles-error' : undefined}
          >
            <legend className="mb-1.5 text-body-s font-medium text-text-secondary">Roles</legend>
            <div className="grid grid-cols-2 gap-2">
              {Object.values(Role).map((r) => (
                <label
                  key={r}
                  htmlFor={`cu-role-${r}`}
                  className="flex items-center gap-2 text-body-s text-text-primary"
                >
                  <input
                    id={`cu-role-${r}`}
                    type="checkbox"
                    value={r}
                    className="size-4 accent-(--lv-color-brand-brass)"
                    {...form.register('roles')}
                  />
                  {ROLE_LABEL[r]}
                </label>
              ))}
            </div>
            {errors.roles && (
              <span id="cu-roles-error" className="text-caption text-state-mismatch">
                {FIELD_HINT.roles}
              </span>
            )}
          </fieldset>
          {field('password', 'Initial password', 'password', 'new-password')}
        </form>
      </DialogContent>
    </Dialog>
  );
}
