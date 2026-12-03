// `make api-client`: docs/api/openapi.yaml → typed fetch functions + TanStack Query hooks. Never edit src/generated.
import { defineConfig } from 'orval';

export default defineConfig({
  lawvault: {
    input: { target: '../../docs/api/openapi.yaml' },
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
});
