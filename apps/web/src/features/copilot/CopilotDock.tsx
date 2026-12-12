import { useGetCase } from '@lawvault/api-client-ts';
import { useParams } from '@tanstack/react-router';
import { Sparkles } from 'lucide-react';
import { useEffect } from 'react';
import { useUi } from '@/app/ui-store';
import { Button } from '@/components/ui/button';
import { Kbd } from '@/components/ui/kbd';
import { Tooltip } from '@/components/ui/tooltip';
import { CopilotPanel } from './CopilotPanel';

/** The case the current route is about, if any (the copilot is case-scoped). */
export function useRouteCaseId(): string | null {
  const p = useParams({ strict: false }) as { caseId?: string };
  return p.caseId ?? null;
}

/** ⌘J / Ctrl J toggles the copilot on case pages (spec §19.10). */
export function useCopilotShortcut(enabled: boolean) {
  const toggle = useUi((s) => s.toggleCopilot);
  useEffect(() => {
    if (!enabled) return;
    const onKey = (e: KeyboardEvent) => {
      if ((e.metaKey || e.ctrlKey) && e.key.toLowerCase() === 'j') {
        e.preventDefault();
        toggle();
      }
    };
    window.addEventListener('keydown', onKey);
    return () => window.removeEventListener('keydown', onKey);
  }, [enabled, toggle]);
}

/** Right-side copilot panel on case routes; keyed by case so a new case starts a new conversation. */
export function CopilotDock() {
  const caseId = useRouteCaseId();
  const open = useUi((s) => s.copilotOpen);
  useCopilotShortcut(!!caseId);
  const c = useGetCase(caseId ?? '', { query: { enabled: !!caseId && open } });
  if (!caseId || !open || !c.data) return null;
  return <CopilotPanel key={caseId} caseId={caseId} caseCode={c.data.code} />;
}

export function CopilotToggle() {
  const caseId = useRouteCaseId();
  const open = useUi((s) => s.copilotOpen);
  const toggle = useUi((s) => s.toggleCopilot);
  if (!caseId) return null;
  return (
    <Tooltip content="Ask about this case (read-only, cites its records)">
      <Button
        variant={open ? 'primary' : 'secondary'}
        size="sm"
        aria-pressed={open}
        onClick={toggle}
      >
        <Sparkles aria-hidden /> Copilot{' '}
        <span className="hidden xl:inline">
          <Kbd>Ctrl J</Kbd>
        </span>
      </Button>
    </Tooltip>
  );
}
