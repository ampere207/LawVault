import type { CopilotAnswer, CopilotStreamEvent } from '@lawvault/api-client-ts';
import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import {
  createMemoryHistory,
  createRootRoute,
  createRouter,
  RouterProvider,
} from '@tanstack/react-router';
import { render, screen, within } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';
import { installApiAuth, useSession } from '@/features/auth/session';
import { AUTH_USER } from '@/test-utils/api';
import { CopilotPanel } from './CopilotPanel';

const CASE = '0193a1b2-0000-7000-8000-00000000ca5e';
const EV = '0193a1b2-0000-7000-8000-0000000000e1';

function answer(over: Partial<CopilotAnswer> = {}): CopilotAnswer {
  return {
    intent: 'QA',
    segments: [
      {
        text: 'Vehicle KA-09-AB-1234 crosses lane 3 at 14:22 (device clock claim).',
        truth: 'FACT',
        citations: ['LV-EV-2026-000001'],
      },
      {
        text: 'Suggestion: Collect the toll plaza CCTV for 14:00 to 15:00',
        truth: 'SUGGESTION',
        citations: ['LV-EV-2026-000001'],
      },
    ],
    citations: [
      { ref: 'LV-EV-2026-000001', kind: 'EVIDENCE', targetId: EV, label: 'Toll CCTV still' },
    ],
    actions: [
      {
        kind: 'CREATE_TASK',
        label: 'Create task…',
        title: 'Collect the toll plaza CCTV for 14:00 to 15:00',
        instructions: 'Proposed by the copilot from LV-EV-2026-000001.',
        lat: 12.31,
        lon: 76.63,
        basedOn: 'LV-EV-2026-000001',
      },
    ],
    notFound: false,
    legal: false,
    engine: 'OLLAMA',
    model: 'qwen2.5:3b',
    external: false,
    dropped: 1,
    latencyMs: 900,
    ...over,
  };
}

interface Seen {
  method: string;
  path: string;
  body: unknown;
}

/** fetch stub: JSON routes plus the SSE messages route. */
function stubApi(events: CopilotStreamEvent[], extra: Record<string, unknown> = {}) {
  const seen: Seen[] = [];
  vi.stubGlobal(
    'fetch',
    vi.fn(async (input: RequestInfo | URL, init: RequestInit = {}) => {
      const path = String(input).replace(/^.*\/api\/v1/, '');
      const method = (init.method ?? 'GET').toUpperCase();
      seen.push({
        method,
        path,
        body: typeof init.body === 'string' ? JSON.parse(init.body) : undefined,
      });
      if (method === 'POST' && path === '/copilot/sessions')
        return Response.json(
          { id: 's1', caseId: CASE, caseCode: 'LV-CASE-2026-0001', createdAt: '', messages: [] },
          { status: 201 },
        );
      if (method === 'POST' && path === '/copilot/sessions/s1/messages')
        return new Response(events.map((e) => `data: ${JSON.stringify(e)}\n\n`).join(''), {
          status: 200,
          headers: { 'content-type': 'text/event-stream' },
        });
      const key = `${method} ${path}`;
      if (key in extra) return Response.json(extra[key], { status: 201 });
      throw new Error(`unmocked ${key}`);
    }),
  );
  return seen;
}

function wrap() {
  const client = new QueryClient({
    defaultOptions: { mutations: { retry: false }, queries: { retry: false } },
  });
  const rootRoute = createRootRoute({
    component: () => <CopilotPanel caseId={CASE} caseCode="LV-CASE-2026-0001" />,
  });
  const router = createRouter({
    routeTree: rootRoute,
    history: createMemoryHistory({ initialEntries: ['/'] }),
  });
  render(
    <QueryClientProvider client={client}>
      <RouterProvider router={router} />
    </QueryClientProvider>,
  );
  return userEvent.setup();
}

const msg = (a: CopilotAnswer): CopilotStreamEvent => ({
  type: 'answer',
  message: { id: 'm1', role: 'ASSISTANT', text: null, answer: a, createdAt: '' },
});

beforeEach(() => {
  installApiAuth();
  useSession.setState({ status: 'signedIn', accessToken: 'access-1', user: AUTH_USER });
});
afterEach(() => vi.unstubAllGlobals());

describe('CopilotPanel', () => {
  it('asks, shows truth-tagged sentences with citation chips, the engine and removed sentences', async () => {
    const seen = stubApi([
      { type: 'status', stage: 'RETRIEVING' },
      { type: 'status', stage: 'VERIFYING' },
      msg(answer()),
    ]);
    const user = wrap();
    await user.type(await screen.findByLabelText('Ask about this case'), 'What happened at 2 pm?');
    await user.click(screen.getByRole('button', { name: /ask/i }));
    expect(await screen.findByText(/crosses lane 3/)).toBeInTheDocument();
    expect(screen.getByText('From records')).toBeInTheDocument();
    expect(screen.getAllByText('Suggestion').length).toBeGreaterThan(0);
    expect(screen.getAllByRole('link', { name: 'LV-EV-2026-000001' })[0]).toHaveAttribute(
      'href',
      `/evidence/${EV}`,
    );
    expect(screen.getByText(/Local AI/)).toBeInTheDocument();
    expect(screen.getByText(/1 unsupported sentence\(s\) removed/)).toBeInTheDocument();
    expect(seen.find((s) => s.path === '/copilot/sessions')?.body).toEqual({ caseId: CASE });
    expect(seen.find((s) => s.path.endsWith('/messages'))?.body).toEqual({
      question: 'What happened at 2 pm?',
    });
  });

  it('creates a proposed task only after confirmation', async () => {
    const seen = stubApi([msg(answer())], {
      [`POST /cases/${CASE}/tasks`]: { id: 't1' },
    });
    const user = wrap();
    await user.click(
      await screen.findByRole('button', { name: 'Give me a briefing on this case' }),
    );
    await user.click(await screen.findByRole('button', { name: /create task/i }));
    expect(seen.some((s) => s.path.endsWith('/tasks'))).toBe(false);
    const dialog = await screen.findByRole('dialog', { name: 'Create this task?' });
    await user.click(within(dialog).getByRole('button', { name: 'Create task' }));
    expect(await screen.findByText('Task created')).toBeInTheDocument();
    expect(seen.find((s) => s.path.endsWith('/tasks'))?.body).toMatchObject({
      title: 'Collect the toll plaza CCTV for 14:00 to 15:00',
      lat: 12.31,
      lon: 76.63,
    });
  });

  it('shows "not found", the counsel banner for legal answers, and External AI when text left the machine', async () => {
    stubApi([
      msg(
        answer({
          notFound: true,
          legal: true,
          engine: 'ANTHROPIC',
          external: true,
          model: 'claude-sonnet-5-5',
          segments: [{ text: 'Not found in available records.', truth: 'FACT', citations: [] }],
          citations: [],
          actions: [],
          dropped: 0,
        }),
      ),
    ]);
    const user = wrap();
    await user.type(await screen.findByLabelText('Ask about this case'), 'What does BNS 999 say?');
    await user.keyboard('{Enter}');
    expect(await screen.findByText('Not found in available records.')).toBeInTheDocument();
    expect(screen.getByText(/Not legal advice/)).toBeInTheDocument();
    expect(screen.getByText('External AI')).toBeInTheDocument();
    expect(screen.queryByText('From records')).toBeNull();
  });

  it('shows a stream error as an alert', async () => {
    stubApi([
      { type: 'error', code: 'COPILOT_UNAVAILABLE', title: 'The AI service is not reachable' },
    ]);
    const user = wrap();
    await user.type(await screen.findByLabelText('Ask about this case'), 'Briefing please');
    await user.keyboard('{Enter}');
    expect(await screen.findByRole('alert')).toHaveTextContent('The AI service is not reachable');
  });
});
