import type { z } from 'zod';
import { problems } from './problem';

/** Parse untrusted input with a contract schema; a failure becomes a 400 VALIDATION_FAILED problem. */
export function parse<T extends z.ZodType>(schema: T, value: unknown): z.infer<T> {
  const r = schema.safeParse(value);
  if (!r.success) {
    const issues = r.error.issues.map((i) => ({ path: i.path.join('.'), message: i.message }));
    throw problems.validation(
      issues.map((i) => `${i.path || '(root)'}: ${i.message}`).join('; '),
      issues,
    );
  }
  return r.data;
}
