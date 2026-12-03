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
import { Link } from '@tanstack/react-router';
import { useUi } from '@/app/ui-store';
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

/** Ledger connection indicator. P1.0 has no ledger, so it honestly says so (no fake pulse). */
function LedgerPulse() {
  return (
    <Tooltip content="No ledger connection in this build. Live block activity arrives with the Fabric network (P1.3).">
      <button
        type="button"
        className="hidden cursor-help items-center gap-2 rounded-full border border-line-subtle px-3 py-1.5 text-caption text-text-secondary lg:inline-flex"
      >
        <span aria-hidden className="size-2 rounded-full bg-state-unavailable" />
        Ledger · not connected
      </button>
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
            className="flex h-10 items-center gap-2.5 rounded-input border border-line-subtle px-3 text-left hover:border-line-strong"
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
          <DropdownMenuItem disabled>
            No cases yet — case management arrives in P1.2
          </DropdownMenuItem>
        </DropdownMenuContent>
      </DropdownMenu>

      <button
        type="button"
        className="flex h-10 flex-1 items-center gap-2 rounded-input border border-line-subtle bg-bg-sunken px-3 text-body-s text-text-secondary hover:border-line-strong lg:max-w-md"
      >
        <Search aria-hidden className="size-4" />
        <span className="flex-1 text-left">Search cases, evidence IDs, hashes…</span>
        <Kbd>Ctrl K</Kbd>
      </button>

      <div className="ml-auto flex items-center gap-2">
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
        <Tooltip content="Alerts">
          <Button variant="ghost" size="icon" aria-label="Alerts">
            <Bell aria-hidden />
          </Button>
        </Tooltip>
        <DropdownMenu>
          <DropdownMenuTrigger asChild>
            <button
              type="button"
              aria-label="Account"
              className="flex size-9 items-center justify-center rounded-full bg-bg-overlay ring-1 ring-line-strong hover:ring-brand-brass"
            >
              <UserRound aria-hidden className="size-4 text-text-secondary" />
            </button>
          </DropdownMenuTrigger>
          <DropdownMenuContent align="end">
            <DropdownMenuLabel>Not signed in</DropdownMenuLabel>
            <DropdownMenuSeparator />
            <DropdownMenuItem asChild>
              <Link to="/login">
                <LogOut aria-hidden /> Go to sign-in
              </Link>
            </DropdownMenuItem>
          </DropdownMenuContent>
        </DropdownMenu>
      </div>
    </header>
  );
}
