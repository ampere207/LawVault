import {
  Bell,
  ChevronsUpDown,
  FolderOpen,
  LogOut,
  Moon,
  Search,
  Sun,
  UserRound,
} from 'lucide-react';
import { useGetLedgerStatus } from '@lawvault/api-client-ts';
import { useQueryClient } from '@tanstack/react-query';
import { useState } from 'react';
import { useUi } from '@/app/ui-store';
import { OrgChip } from '@/components/ds/OrgChip';
import { Link } from '@tanstack/react-router';
import { AlertsBellCount } from '@/features/alerts/AlertsPanel';
import { hasRole, signOut, useSession } from '@/features/auth/session';
import { CopilotToggle } from '@/features/copilot/CopilotDock';
import { Button } from '@/components/ui/button';
import { Kbd } from '@/components/ui/kbd';
import { Tooltip } from '@/components/ui/tooltip';
import {
  DropdownMenu,
  DropdownMenuContent,
  DropdownMenuItem,
  DropdownMenuLabel,
  DropdownMenuSeparator,
  DropdownMenuTrigger,
} from '@/components/ui/dropdown-menu';

/**
 * Ledger connection indicator (spec §19.4). Reads the API's live probe; it never pulses unless the ledger answered.
 */
export function LedgerPulse() {
  const q = useGetLedgerStatus({ query: { refetchInterval: 30_000, retry: false } });
  const s = q.data;
  const [dot, label, tip] = !s
    ? q.isError
      ? [
          'bg-state-unavailable',
          'Ledger · status unknown',
          'The ledger status could not be read from the API.',
        ]
      : ['bg-state-unavailable', 'Ledger · checking…', 'Checking the ledger connection.']
    : s.state === 'UNAVAILABLE'
      ? [
          'bg-state-mismatch',
          'Ledger · unreachable',
          `The API cannot reach the ledger. ${s.pendingSubmissions} step(s) are queued and will be recorded when it is back.`,
        ]
      : [
          s.pendingSubmissions > 0 ? 'bg-state-pending' : 'bg-state-verified',
          s.mode === 'mock' ? 'Ledger · mock' : `Ledger · ${s.channel}`,
          `${s.mode === 'mock' ? 'Mock ledger (development only).' : 'Connected to the permissioned ledger.'} ` +
            `${s.pendingSubmissions} queued, ${s.failedSubmissions} refused. Checked ${new Date(s.checkedAt).toLocaleTimeString()}.`,
        ];
  return (
    <Tooltip content={tip}>
      <button
        type="button"
        aria-label={`${label}. ${tip}`}
        className="hidden min-w-0 cursor-help items-center gap-2 whitespace-nowrap rounded-full border border-line-subtle px-3 py-1.5 text-caption text-text-secondary lg:inline-flex"
      >
        <span aria-hidden className={`size-2 shrink-0 rounded-full ${dot}`} />
        <span aria-hidden className="max-w-24 truncate xl:max-w-none">
          {label}
        </span>
      </button>
    </Tooltip>
  );
}

const ROLE_LABEL: Record<string, string> = {
  FIELD_OFFICER: 'Field officer',
  INVESTIGATOR: 'Investigator',
  FORENSIC_ANALYST: 'Forensic analyst',
  SUPERVISOR: 'Supervisor',
  LEGAL_REVIEWER: 'Legal reviewer',
  SYSTEM_ADMIN: 'System admin',
};

function AccountMenu() {
  const user = useSession((s) => s.user);
  const queryClient = useQueryClient();
  const [signingOut, setSigningOut] = useState(false);

  const onSignOut = async () => {
    setSigningOut(true);
    try {
      await signOut();
    } finally {
      queryClient.clear();
    }
  };

  return (
    <DropdownMenu>
      <DropdownMenuTrigger asChild>
        <button
          type="button"
          aria-label={user ? `Account: ${user.name}` : 'Account'}
          className="flex size-9 items-center justify-center rounded-full bg-bg-overlay ring-1 ring-line-strong hover:ring-brand-brass"
        >
          <UserRound aria-hidden className="size-4 text-text-secondary" />
        </button>
      </DropdownMenuTrigger>
      <DropdownMenuContent align="end" className="min-w-60">
        {user && (
          <DropdownMenuLabel className="flex flex-col gap-1.5 font-normal normal-case">
            <span className="text-body-s font-semibold text-text-primary">{user.name}</span>
            <span className="font-mono text-caption text-text-secondary">{user.username}</span>
            <span className="flex flex-wrap items-center gap-1.5">
              <OrgChip org={user.org} />
              <span className="text-caption text-text-secondary">
                {user.roles.map((r) => ROLE_LABEL[r] ?? r).join(' · ')}
              </span>
            </span>
          </DropdownMenuLabel>
        )}
        <DropdownMenuSeparator />
        <DropdownMenuItem disabled={signingOut} onSelect={() => void onSignOut()}>
          <LogOut aria-hidden /> {signingOut ? 'Signing out…' : 'Sign out'}
        </DropdownMenuItem>
      </DropdownMenuContent>
    </DropdownMenu>
  );
}

/** Bell with the open-alert count (supervisors and admins; polled every 30 s). Opens the Alerts inbox. */
function AlertsBell() {
  const user = useSession((s) => s.user);
  // Case leads (investigators) receive the alerts of their cases too.
  const recipient = hasRole(user, 'SUPERVISOR', 'SYSTEM_ADMIN', 'INVESTIGATOR');
  return (
    <Tooltip content="Alerts">
      <Button variant="ghost" size="icon" asChild>
        <Link to="/alerts" aria-label="Alerts" className="relative">
          <Bell aria-hidden />
          <AlertsBellCount enabled={recipient} />
        </Link>
      </Button>
    </Tooltip>
  );
}

export function TopBar() {
  const theme = useUi((s) => s.theme);
  const toggleTheme = useUi((s) => s.toggleTheme);

  return (
    <header className="flex h-16 shrink-0 items-center gap-3 border-b border-line-subtle bg-bg-base/80 px-5 backdrop-blur">
      <DropdownMenu>
        <DropdownMenuTrigger asChild>
          <button
            type="button"
            className="flex h-10 shrink-0 items-center gap-2.5 whitespace-nowrap rounded-input border border-line-subtle px-3 text-left hover:border-line-strong"
          >
            <FolderOpen aria-hidden className="size-4 text-text-secondary" />
            <span className="flex flex-col leading-none">
              <span className="text-caption text-text-secondary">Case</span>
              <span className="text-body-s font-medium">None selected</span>
            </span>
            <ChevronsUpDown aria-hidden className="size-4 text-text-tertiary" />
          </button>
        </DropdownMenuTrigger>
        <DropdownMenuContent align="start">
          <DropdownMenuLabel>Your cases</DropdownMenuLabel>
          <DropdownMenuItem disabled>Open a case from the Cases page</DropdownMenuItem>
        </DropdownMenuContent>
      </DropdownMenu>

      <button
        type="button"
        className="flex h-10 min-w-40 flex-1 items-center gap-2 rounded-input border border-line-subtle bg-bg-sunken px-3 text-body-s text-text-secondary hover:border-line-strong lg:max-w-md"
      >
        <Search aria-hidden className="size-4 shrink-0" />
        <span className="min-w-0 flex-1 truncate text-left">
          Search cases, evidence IDs, hashes…
        </span>
        <span className="hidden xl:inline">
          <Kbd>Ctrl K</Kbd>
        </span>
      </button>

      <div className="ml-auto flex items-center gap-2">
        <CopilotToggle />
        <LedgerPulse />
        <Tooltip
          content={
            theme === 'dark' ? 'Switch to light (Paper Record)' : 'Switch to dark (Midnight Ledger)'
          }
        >
          <Button
            variant="ghost"
            size="icon"
            onClick={toggleTheme}
            aria-label="Toggle colour theme"
          >
            {theme === 'dark' ? <Sun aria-hidden /> : <Moon aria-hidden />}
          </Button>
        </Tooltip>
        <AlertsBell />
        <AccountMenu />
      </div>
    </header>
  );
}
