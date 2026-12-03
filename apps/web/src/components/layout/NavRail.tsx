import { Link } from '@tanstack/react-router';
import {
  Bell,
  BookOpenText,
  FolderKanban,
  House,
  PanelLeftClose,
  PanelLeftOpen,
  QrCode,
  Settings2,
  Stamp,
  type LucideIcon,
} from 'lucide-react';
import { BrandMark } from '@/components/ds/BrandMark';
import { Tooltip } from '@/components/ui/tooltip';
import { useUi } from '@/app/ui-store';
import { cn } from '@/lib/cn';

interface NavItem {
  to: '/' | '/cases' | '/approvals' | '/alerts' | '/verify' | '/legal' | '/admin';
  label: string;
  icon: LucideIcon;
}

// Spec §19.5 web primary nav. Admin is role-gated from P1.1.
const NAV: NavItem[] = [
  { to: '/', label: 'Home', icon: House },
  { to: '/cases', label: 'Cases', icon: FolderKanban },
  { to: '/approvals', label: 'Approvals', icon: Stamp },
  { to: '/alerts', label: 'Alerts', icon: Bell },
  { to: '/verify', label: 'Verify', icon: QrCode },
  { to: '/legal', label: 'Legal', icon: BookOpenText },
  { to: '/admin', label: 'Admin', icon: Settings2 },
];

export function NavRail() {
  const collapsed = useUi((s) => s.navCollapsed);
  const toggle = useUi((s) => s.toggleNav);

  return (
    <nav
      aria-label="Primary"
      data-collapsed={collapsed}
      className={cn(
        'raised flex h-full shrink-0 flex-col border-r border-line-subtle transition-[width] duration-(--lv-duration-standard) ease-out',
        collapsed ? 'w-16' : 'w-58',
      )}
    >
      <div
        className={cn(
          'flex h-16 items-center border-b border-line-subtle',
          collapsed ? 'justify-center' : 'px-4',
        )}
      >
        <BrandMark withWordmark={!collapsed} />
      </div>
      <ul className="flex flex-1 flex-col gap-1 p-2">
        {NAV.map((item) => {
          const Icon = item.icon;
          const link = (
            <Link
              to={item.to}
              activeOptions={{ exact: item.to === '/' }}
              className={cn(
                'group relative flex h-10 items-center gap-3 rounded-input text-body-s font-medium text-text-secondary',
                'hover:bg-bg-overlay hover:text-text-primary data-[status=active]:bg-bg-overlay data-[status=active]:text-text-primary',
                collapsed ? 'justify-center' : 'px-3',
              )}
            >
              <span
                aria-hidden
                className="absolute top-2 bottom-2 left-0 w-0.5 rounded-full bg-brand-brass opacity-0 group-data-[status=active]:opacity-100"
              />
              <Icon
                aria-hidden
                className="size-[18px] shrink-0 group-data-[status=active]:text-brand-brass"
              />
              {collapsed ? <span className="sr-only">{item.label}</span> : item.label}
            </Link>
          );
          return (
            <li key={item.to}>
              {collapsed ? (
                <Tooltip content={item.label} side="right">
                  {link}
                </Tooltip>
              ) : (
                link
              )}
            </li>
          );
        })}
      </ul>
      <div className="border-t border-line-subtle p-2">
        <button
          type="button"
          onClick={toggle}
          aria-label={collapsed ? 'Expand navigation' : 'Collapse navigation'}
          aria-expanded={!collapsed}
          className={cn(
            'flex h-10 w-full items-center gap-3 rounded-input text-body-s text-text-secondary hover:bg-bg-overlay hover:text-text-primary',
            collapsed ? 'justify-center' : 'px-3',
          )}
        >
          {collapsed ? (
            <PanelLeftOpen aria-hidden className="size-[18px]" />
          ) : (
            <PanelLeftClose aria-hidden className="size-[18px]" />
          )}
          {!collapsed && 'Collapse'}
        </button>
      </div>
    </nav>
  );
}
