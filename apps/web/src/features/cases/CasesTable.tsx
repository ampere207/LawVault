import type { CaseSummary } from '@lawvault/api-client-ts';
import { createColumnHelper, tableFeatures, useTable } from '@tanstack/react-table';
import { Link } from '@tanstack/react-router';
import { OrgChip } from '@/components/ds/OrgChip';
import { formatInstant } from '@/lib/format';
import { CASE_ROLE, CASE_STATUS } from './labels';

const features = tableFeatures({});
const helper = createColumnHelper<typeof features, CaseSummary>();

const columns = helper.columns([
  helper.accessor('title', {
    header: 'Case',
    cell: (c) => (
      <Link
        to="/cases/$caseId"
        params={{ caseId: c.row.original.id }}
        className="flex flex-col rounded-input focus-visible:ring-2 focus-visible:ring-brand-brass/40 focus-visible:outline-none"
      >
        <span className="font-mono text-caption text-text-secondary">{c.row.original.code}</span>
        <span className="font-medium text-text-primary hover:underline">{c.getValue()}</span>
      </Link>
    ),
  }),
  helper.accessor('status', { header: 'Status', cell: (c) => CASE_STATUS[c.getValue()] }),
  helper.accessor('policeStation', { header: 'Police station' }),
  helper.accessor('lead', {
    header: 'Lead',
    cell: (c) => (
      <span className="inline-flex items-center gap-2">
        {c.getValue().name}
        <OrgChip org={c.getValue().org} />
      </span>
    ),
  }),
  helper.accessor('myRole', {
    header: 'Your role',
    cell: (c) => {
      const r = c.getValue();
      return r ? CASE_ROLE[r] : 'Supervising';
    },
  }),
  helper.accessor('evidenceCount', {
    header: 'Evidence',
    cell: (c) => <span className="tabular">{c.getValue()}</span>,
  }),
  helper.accessor('updatedAt', {
    header: 'Updated',
    cell: (c) => <span className="tabular">{formatInstant(c.getValue())}</span>,
  }),
]);

export function CasesTable({ cases }: { cases: CaseSummary[] }) {
  const table = useTable({ features, columns, data: cases });
  return (
    <div className="overflow-x-auto">
      <table className="w-full text-left text-body-s">
        <caption className="sr-only">Your cases</caption>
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
            <tr
              key={row.id}
              className="border-b border-line-subtle last:border-0 hover:bg-bg-overlay/40"
            >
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
