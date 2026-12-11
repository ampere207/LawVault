import { Injectable } from '@nestjs/common';
import { config } from '../../common/config';
import { Problem } from '../../common/problem';
import type { Features } from './insider-features';

export interface ScoreReason {
  feature: string;
  label: string;
  value: number;
  typical: number;
  deviation: number;
}

export interface ScoreResult {
  engine: string;
  modelVersion: string;
  threshold: number;
  trainedOn: { synthetic: number; history: number };
  limitations: string;
  results: { key: string; day: string; score: number; flagged: boolean; reasons: ScoreReason[] }[];
}

/**
 * Port to the AI service's insider-threat model (spec §13.7, internal network only). Rows carry an opaque key
 * and numeric features; no names, ids of evidence or content leave the API.
 */
@Injectable()
export class InsiderScorer {
  async score(
    rows: { key: string; day: string; features: Features }[],
    history: Features[],
  ): Promise<ScoreResult> {
    const { AI_SERVICE_URL: url, AI_SERVICE_TOKEN: token } = config();
    if (!url || !token)
      throw new Problem(503, 'AI_UNAVAILABLE', 'The AI service is not configured');
    let res: Response;
    try {
      res = await fetch(`${url}/insider/score`, {
        method: 'POST',
        headers: { 'content-type': 'application/json', 'x-lv-service-token': token },
        body: JSON.stringify({ rows, history }),
        signal: AbortSignal.timeout(60_000),
      });
    } catch {
      throw new Problem(503, 'AI_UNAVAILABLE', 'The AI service is not reachable');
    }
    if (!res.ok) throw new Problem(503, 'AI_UNAVAILABLE', `AI service answered ${res.status}`);
    return (await res.json()) as ScoreResult;
  }
}
