import { Injectable } from '@nestjs/common';
import type { z } from 'zod';
import { config } from '../../common/config';
import { Problem } from '../../common/problem';
import { OrchestratorLineSchema } from '../../contracts/copilot';

export type OrchestratorLine = z.infer<typeof OrchestratorLineSchema>;

export interface OrchestratorRequest {
  question: string;
  caseId: string;
  caseCode: string;
  scopeToken: string;
}

/**
 * Calls the AI service's copilot orchestrator (internal network only) and reads its NDJSON stream: status lines,
 * then exactly one answer. The scope token travels with the request; the AI service uses it for every tool call.
 */
@Injectable()
export class OrchestratorClient {
  async answer(
    req: OrchestratorRequest,
    onStatus: (stage: 'RETRIEVING' | 'GENERATING' | 'VERIFYING') => void,
  ): Promise<Extract<OrchestratorLine, { type: 'answer' }>> {
    const { AI_SERVICE_URL: url, AI_SERVICE_TOKEN: token, COPILOT_TIMEOUT_MS } = config();
    if (!url || !token)
      throw new Problem(503, 'COPILOT_UNAVAILABLE', 'The copilot is not configured');
    let res: Response;
    try {
      res = await fetch(`${url}/copilot/answer`, {
        method: 'POST',
        headers: {
          'content-type': 'application/json',
          'x-lv-service-token': token,
          authorization: `Bearer ${req.scopeToken}`,
        },
        body: JSON.stringify({
          question: req.question,
          caseId: req.caseId,
          caseCode: req.caseCode,
        }),
        signal: AbortSignal.timeout(COPILOT_TIMEOUT_MS),
      });
    } catch {
      throw new Problem(503, 'COPILOT_UNAVAILABLE', 'The AI service is not reachable');
    }
    if (!res.ok || !res.body)
      throw new Problem(503, 'COPILOT_UNAVAILABLE', `AI service answered ${res.status}`);
    const decoder = new TextDecoder();
    let buf = '';
    let answer: Extract<OrchestratorLine, { type: 'answer' }> | null = null;
    const handle = (raw: string) => {
      if (!raw.trim()) return;
      const line = OrchestratorLineSchema.parse(JSON.parse(raw));
      if (line.type === 'status') onStatus(line.stage);
      else if (line.type === 'answer') answer = line;
      else throw new Problem(503, 'COPILOT_UNAVAILABLE', `Copilot failed (${line.code})`);
    };
    try {
      for await (const chunk of res.body as AsyncIterable<Uint8Array>) {
        buf += decoder.decode(chunk, { stream: true });
        let i: number;
        while ((i = buf.indexOf('\n')) >= 0) {
          handle(buf.slice(0, i));
          buf = buf.slice(i + 1);
        }
      }
      handle(buf);
    } catch (e) {
      if (e instanceof Problem) throw e;
      throw new Problem(503, 'COPILOT_UNAVAILABLE', 'The copilot answer could not be read');
    }
    if (!answer) throw new Problem(503, 'COPILOT_UNAVAILABLE', 'The copilot gave no answer');
    return answer;
  }
}
