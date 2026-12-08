// Hand-written SSE reader for POST /copilot/sessions/{id}/messages (orval does not generate streaming calls).
// Types come from the generated models; auth, CSRF and refresh-once come from lvFetchRaw.
import type { CopilotStreamEvent } from './generated/model';
import { ApiError, lvFetchRaw } from './http';

/**
 * Asks the copilot and calls `onEvent` for each server-sent event (stages, then the verified answer, or an error).
 * Resolves when the stream ends. A refusal before the stream opens rejects with ApiError, like any other call.
 */
export async function askCopilotStream(
  sessionId: string,
  question: string,
  onEvent: (e: CopilotStreamEvent) => void,
  signal?: AbortSignal,
): Promise<void> {
  const res = await lvFetchRaw(`/copilot/sessions/${encodeURIComponent(sessionId)}/messages`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json', Accept: 'text/event-stream' },
    body: JSON.stringify({ question }),
    signal,
  });
  if (!res.body)
    throw new ApiError({
      type: 'about:blank',
      title: 'Empty response',
      status: 502,
      code: 'COPILOT_UNAVAILABLE',
    });
  const reader = res.body.getReader();
  const decoder = new TextDecoder();
  let buf = '';
  const flush = (block: string) => {
    const data = block
      .split('\n')
      .filter((l) => l.startsWith('data:'))
      .map((l) => l.slice(5).trimStart())
      .join('\n');
    if (data) onEvent(JSON.parse(data) as CopilotStreamEvent);
  };
  for (;;) {
    const { done, value } = await reader.read();
    if (done) break;
    buf += decoder.decode(value, { stream: true });
    let i: number;
    while ((i = buf.indexOf('\n\n')) >= 0) {
      flush(buf.slice(0, i));
      buf = buf.slice(i + 2);
    }
  }
  if (buf.trim()) flush(buf);
}
