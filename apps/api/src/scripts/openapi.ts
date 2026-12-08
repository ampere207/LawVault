// Generates docs/api/openapi.yaml (OpenAPI 3.1) from the zod route registry (spec §11.1, CLAUDE.md §4).
// Usage (via `make api-client`): node dist/scripts/openapi.js <output.yaml>
import { writeFileSync } from 'node:fs';
import { stringify } from 'yaml';
import { z } from 'zod';
import { contracts, ProblemSchema, type RouteContract } from '../contracts';

type Json = Record<string, unknown>;
type Io = 'input' | 'output';

const REF_PREFIX = '#/components/schemas/';

/** Formats whose zod-generated regex adds nothing for clients (and trips some generators). */
const FORMATS_WITHOUT_PATTERN = new Set(['uuid', 'email', 'date-time']);

function clean(node: unknown): unknown {
  if (Array.isArray(node)) return node.map(clean);
  if (node === null || typeof node !== 'object') return node;
  const out: Json = {};
  const src = node as Json;
  for (const [k, v] of Object.entries(src)) {
    if (k === '$schema' || k === '$id' || k === '$defs') continue;
    if (k === 'pattern' && FORMATS_WITHOUT_PATTERN.has(String(src['format']))) continue;
    if (k === '$ref' && typeof v === 'string') {
      out[k] = v.replace('#/$defs/', REF_PREFIX);
      continue;
    }
    // zod emits this only for output schemas; the server rejects unknown fields regardless, and keeping it
    // would split every component into input/output twins.
    if (k === 'additionalProperties' && v === false) continue;
    // ±2^53 bounds are zod's way of saying "safe integer"; they are noise in the contract.
    if ((k === 'minimum' || k === 'maximum') && Math.abs(Number(v)) === Number.MAX_SAFE_INTEGER)
      continue;
    out[k] = clean(v);
  }
  return out;
}

class Components {
  readonly schemas: Record<string, Json> = {};

  /** Converts a schema, hoisting every named (`.meta({ id })`) sub-schema into components. */
  convert(schema: z.ZodType, io: Io): Json {
    const raw = z.toJSONSchema(schema, {
      io,
      unrepresentable: 'any',
      target: 'draft-2020-12',
    }) as Json;
    const defs = (raw['$defs'] ?? {}) as Record<string, Json>;
    for (const [id, def] of Object.entries(defs)) this.add(id, clean(def) as Json);
    const id = z.globalRegistry.get(schema)?.id;
    const body = clean(raw) as Json;
    if (!id) return body;
    // A named top-level schema comes back as a $ref to its own (already hoisted) $defs entry.
    if (body['$ref'] !== REF_PREFIX + id) this.add(id, body);
    return { $ref: REF_PREFIX + id };
  }

  private add(id: string, def: Json) {
    const existing = this.schemas[id];
    if (existing && JSON.stringify(existing) !== JSON.stringify(def)) {
      // Same named schema with a different input/output shape (e.g. defaults): keep both, explicitly named.
      const alt = `${id}Input`;
      const prev = this.schemas[alt];
      if (prev && JSON.stringify(prev) !== JSON.stringify(def))
        throw new Error(`conflicting definitions for schema ${id}`);
      this.schemas[alt] = def;
      return;
    }
    this.schemas[id] = def;
  }
}

function parameters(c: RouteContract, comps: Components): Json[] {
  const out: Json[] = [];
  const add = (where: 'path' | 'query', obj?: z.ZodObject) => {
    if (!obj) return;
    const js = comps.convert(obj, 'input');
    const props = (js['properties'] ?? {}) as Record<string, Json>;
    const required = new Set((js['required'] ?? []) as string[]);
    for (const [name, schema] of Object.entries(props)) {
      const { description, ...rest } = schema;
      out.push({
        name,
        in: where,
        required: where === 'path' || required.has(name),
        ...(description ? { description } : {}),
        schema: rest,
      });
    }
  };
  add('path', c.params);
  add('query', c.query);
  if (c.errors.includes('IDEMPOTENCY_KEY_REQUIRED'))
    out.push({
      name: 'Idempotency-Key',
      in: 'header',
      required: true,
      description:
        'Client-generated unique key; retries with the same key return the stored response (24 h).',
      schema: { type: 'string', minLength: 8, maxLength: 128 },
    });
  return out;
}

export function buildOpenApi(): Json {
  const comps = new Components();
  const problemRef = comps.convert(ProblemSchema, 'output');
  const paths: Record<string, Json> = {};
  for (const c of [...contracts].sort(
    (a, b) => a.path.localeCompare(b.path) || a.method.localeCompare(b.method),
  )) {
    const params = parameters(c, comps);
    const success: Json =
      c.response.schema === null
        ? c.response.binary
          ? {
              description: 'OK (raw bytes)',
              content: {
                'application/octet-stream': { schema: { type: 'string', format: 'binary' } },
              },
            }
          : { description: 'No content' }
        : c.response.stream
          ? {
              description: 'OK (text/event-stream; each data line is one event)',
              content: {
                'text/event-stream': { schema: comps.convert(c.response.schema, 'output') },
              },
            }
          : {
              description: 'OK',
              content: {
                'application/json': { schema: comps.convert(c.response.schema, 'output') },
              },
            };
    const op: Json = {
      operationId: c.operationId,
      summary: c.summary,
      tags: c.tags,
      ...(c.auth ? {} : { security: [] }),
      ...(params.length ? { parameters: params } : {}),
      ...(c.body
        ? {
            requestBody: {
              required: true,
              content: { 'application/json': { schema: comps.convert(c.body, 'input') } },
            },
          }
        : {}),
      responses: {
        [String(c.response.status)]: success,
        default: {
          description: `Problem details. Possible codes: ${c.errors.join(', ') || 'none'}.`,
          content: { 'application/problem+json': { schema: problemRef } },
        },
      },
      'x-error-codes': c.errors,
    };
    paths[c.path] = { ...(paths[c.path] ?? {}), [c.method]: op };
  }
  const schemas = Object.fromEntries(
    Object.entries(comps.schemas).sort(([a], [b]) => a.localeCompare(b)),
  );
  return {
    openapi: '3.1.0',
    info: {
      title: 'LawVault API',
      version: '0.1.0',
      description:
        'Generated from apps/api/src/contracts by `make api-client`. Do not edit by hand. ' +
        'Errors are RFC 9457 problem details with a stable `code`. Web clients send `X-CSRF-Token` on refresh; ' +
        'mobile clients send `X-Client: mobile` to receive the refresh token in the body.',
    },
    servers: [{ url: '/api/v1' }],
    security: [{ bearer: [] }],
    paths,
    components: {
      schemas,
      securitySchemes: { bearer: { type: 'http', scheme: 'bearer', bearerFormat: 'JWT' } },
    },
  };
}

export function renderOpenApiYaml(): string {
  return `# GENERATED by apps/api/src/scripts/openapi.ts (make api-client). Do not edit.\n${stringify(buildOpenApi(), { lineWidth: 0, aliasDuplicateObjects: false })}`;
}

if (require.main === module) {
  const out = process.argv[2];
  if (!out) throw new Error('usage: openapi.js <output.yaml>');
  writeFileSync(out, renderOpenApiYaml());
  console.log(`wrote ${out} (${contracts.length} operations)`);
}
