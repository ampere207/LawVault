import type { z } from 'zod';

/**
 * Contract registry: every HTTP route is declared once with zod schemas. Controllers validate with these schemas
 * and `scripts/openapi.ts` turns the same declarations into docs/api/openapi.yaml, from which the TS and Dart
 * clients are generated (`make api-client`). No hand-written DTOs anywhere (CLAUDE.md §4).
 */
export interface RouteContract {
  operationId: string;
  method: 'get' | 'post' | 'patch' | 'delete';
  /** OpenAPI-style path below /api/v1, e.g. /admin/users/{id} */
  path: string;
  summary: string;
  tags: string[];
  /** false = public (no bearer token). */
  auth: boolean;
  body?: z.ZodType;
  query?: z.ZodObject;
  params?: z.ZodObject;
  /** Success response schema; null = no content, unless `binary` (a raw byte stream, e.g. evidence content). */
  /** `stream`: the body is text/event-stream; `schema` describes one event (each `data:` line). */
  response: { status: number; schema: z.ZodType | null; binary?: boolean; stream?: boolean };
  /** Stable problem `code`s this route can return. */
  errors: string[];
}

export const contracts: RouteContract[] = [];

export function route<const T extends RouteContract>(def: T): T {
  if (contracts.some((c) => c.operationId === def.operationId))
    throw new Error(`duplicate operationId ${def.operationId}`);
  contracts.push(def);
  return def;
}
