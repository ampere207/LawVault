import { readFileSync } from 'node:fs';
import { join } from 'node:path';
import { describe, expect, it } from 'vitest';
import { contracts } from '../src/contracts';
import { buildOpenApi, renderOpenApiYaml } from '../src/scripts/openapi';

type Op = {
  operationId: string;
  security?: unknown[];
  parameters?: Array<{ name: string; in: string; required: boolean }>;
};

describe('OpenAPI contract (docs/api/openapi.yaml)', () => {
  const doc = buildOpenApi() as { paths: Record<string, Record<string, Op>> };
  const ops = Object.entries(doc.paths).flatMap(([path, methods]) =>
    Object.entries(methods).map(([method, op]) => ({ path, method, op })),
  );

  it('is up to date with the zod route registry (run `make api-client`)', () => {
    const committed = readFileSync(join(__dirname, '../../../docs/api/openapi.yaml'), 'utf8');
    expect(committed).toBe(renderOpenApiYaml());
  });

  it('documents every registered route exactly once', () => {
    expect(ops.map((o) => o.op.operationId).sort()).toEqual(
      contracts.map((c) => c.operationId).sort(),
    );
  });

  it('declares every path template parameter', () => {
    for (const { path, op } of ops) {
      const declared = (op.parameters ?? []).filter((p) => p.in === 'path').map((p) => p.name);
      const inPath = [...path.matchAll(/\{(\w+)\}/g)].map((m) => m[1]);
      expect(declared.sort(), path).toEqual(inPath.sort());
    }
  });

  it('marks public routes and requires Idempotency-Key on create POSTs', () => {
    for (const c of contracts) {
      const op = doc.paths[c.path]?.[c.method];
      expect(op, c.operationId).toBeDefined();
      if (!c.auth) expect(op?.security, c.operationId).toEqual([]);
      if (c.errors.includes('IDEMPOTENCY_KEY_REQUIRED'))
        expect(op?.parameters).toContainEqual(
          expect.objectContaining({ name: 'Idempotency-Key', in: 'header', required: true }),
        );
    }
  });
});
