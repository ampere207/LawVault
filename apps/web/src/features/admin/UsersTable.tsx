import type { UserSummary } from '@lawvault/api-client-ts';
import { createColumnHelper, tableFeatures, useTable } from '@tanstack/react-table';
import { OrgChip } from '@/components/ds/OrgChip';
import { formatInstant } from '@/lib/format';
import { cn } from '@/lib/cn';
import { ROLE_LABEL, STATUS_LABEL } from './labels';
import { UserActions } from './UserActions';

// Module scope: stable features and columns (TanStack Table v9 requirement).
const features = tableFeatures({});
const helper = createColumnHelper<typeof features, UserSummary>();

const STATUS_DOT: Record<UserSummary['status'], string> = {
  ACTIVE: 'bg-state-verified',
  SUSPENDED: 'bg-state-pending',
  REVOKED: 'bg-state-mismatch',
};

const columns = helper.columns([
  helper.accessor('name', {
    header: 'User',
    cell: (c) => (
      <span className="flex flex-col">
        <span className="font-medium text-text-primary">{c.getValue()}</span>
        <span className="font-mono text-caption text-text-secondary">
          {c.row.original.username}
        </span>
      </span>
    ),
  }),
  helper.accessor('org', { header: 'Organisation', cell: (c) => <OrgChip org={c.getValue()} /> }),
  helper.accessor('roles', {
    header: 'Roles',
    cell: (c) =>
      c
        .getValue()
        .map((r) => ROLE_LABEL[r])
        .join(', '),
  }),
  helper.accessor('status', {
    header: 'Status',
    cell: (c) => (
      <span className="inline-flex items-center gap-2">
        <span aria-hidden className={cn('size-2 rounded-full', STATUS_DOT[c.getValue()])} />
        {STATUS_LABEL[c.getValue()]}
      </span>
    ),
  }),
  helper.accessor('mfaEnrolled', {
    header: 'Authenticator',
    cell: (c) => (c.getValue() ? 'Set up' : 'Not set up yet'),
  }),
  helper.accessor('lastLoginAt', {
    header: 'Last sign-in',
    cell: (c) => {
      const v = c.getValue();
      return v ? <span className="tabular">{formatInstant(v)}</span> : 'Never';
    },
  }),
  helper.display({
    id: 'actions',
    header: () => <span className="sr-only">Actions</span>,
    cell: (c) => <UserActions user={c.row.original} />,
  }),
]);

export function UsersTable({ users }: { users: UserSummary[] }) {
  const table = useTable({ features, columns, data: users });
  return (
    <div className="overflow-x-auto">
      <table className="w-full text-left text-body-s">
        <caption className="sr-only">User accounts</caption>
        <thead>
          {table.getHeaderGroups().map((group) => (
            <tr key={group.id} className="border-b border-line-subtle">
              {group.headers.map((header) => (
                <th
                  key={header.id}
                  scope="col"
                  className="px-4 py-3 text-caption font-medium tracking-wider text-text-secondary uppercase"
                >
                  {header.isPlaceholder ? null : <table.FlexRender header={header} />}
                </th>
              ))}
            </tr>
          ))}
        </thead>
        <tbody>
          {table.getRowModel().rows.map((row) => (
            <tr key={row.id} className="border-b border-line-subtle last:border-0">
              {row.getAllCells().map((cell) => (
                <td key={cell.id} className="px-4 py-3 align-middle text-text-primary">
                  <table.FlexRender cell={cell} />
                </td>
              ))}
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  );
}
