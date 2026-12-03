// `make api-client`: docs/api/openapi.yaml → typed fetch functions + TanStack Query hooks, and zod schemas for
// forms (react-hook-form). Never edit src/generated.
import { defineConfig } from 'orval';

const input = { target: '../../docs/api/openapi.yaml' };

export default defineConfig({
  lawvault: {
    input,
    output: {
      mode: 'tags-split',
      target: 'src/generated/endpoints.ts',
      schemas: 'src/generated/model',
      client: 'react-query',
      httpClient: 'fetch',
      clean: true,
      override: {
        mutator: { path: 'src/http.ts', name: 'lvFetch' },
        fetch: { includeHttpResponseReturnType: false },
        query: { signal: true },
      },
    },
  },
  lawvaultZod: {
    input,
    output: {
      mode: 'tags-split',
      target: 'src/generated-zod/schemas.ts',
      client: 'zod',
      fileExtension: '.zod.ts',
      clean: true,
    },
  },
});
