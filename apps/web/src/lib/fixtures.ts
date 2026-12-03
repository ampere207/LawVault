// Illustrative, clearly fictional sample data for Storybook and the dev gallery only (spec §3.3 personas).
// Never imported by application routes.
import type { TimeClaim } from './domain';

export const SAMPLE_HASH_A = '9f3a6b0c2d41e8f7a5c3b2e1d0f9a8b7c6d5e4f3a2b1c0d9e8f7a6b5c4d3c21e';
export const SAMPLE_HASH_B = '9f3a6b0c2d41e8f7a5c3b2e1d0f9a8b7c6d5e4f3a2b1c0d9e8f7a6b5c4d3c21f';
export const SAMPLE_HASH_C = '04d1e9b7aa6c3f5028e4b19d7c6a5f3e2d1c0b9a8f7e6d5c4b3a29180f7e6d5c';

export const at = (
  iso: string,
  source: TimeClaim['source'],
  uncertaintySec?: number,
): TimeClaim => ({
  value: iso,
  source,
  ...(uncertaintySec === undefined ? {} : { uncertaintySec }),
});
