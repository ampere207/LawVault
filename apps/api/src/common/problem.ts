import { HttpException } from '@nestjs/common';

/** Error with a stable machine-readable code, rendered as RFC 9457 problem details (spec §11.1). */
export class Problem extends HttpException {
  constructor(
    status: number,
    readonly code: string,
    title: string,
    readonly detail?: string,
    readonly extra?: Record<string, unknown>,
    /** Response headers the status needs (e.g. Content-Range on 416). Never secrets. */
    readonly headers?: Record<string, string>,
  ) {
    super(title, status);
  }
}

export const problems = {
  validation: (detail: string, issues?: unknown) =>
    new Problem(400, 'VALIDATION_FAILED', 'Request is not valid', detail, { issues }),
  unauthenticated: (code = 'UNAUTHENTICATED', detail?: string) =>
    new Problem(401, code, 'Authentication required', detail),
  forbidden: (reason: string, requires?: string) =>
    new Problem(
      403,
      requires === 'APPROVAL'
        ? 'APPROVAL_REQUIRED'
        : requires === 'MFA_STEP_UP'
          ? 'MFA_REQUIRED'
          : 'FORBIDDEN',
      'Not allowed',
      reason,
      { reason, ...(requires ? { requires } : {}) },
    ),
  notFound: (what: string) => new Problem(404, 'NOT_FOUND', `${what} not found`),
  conflict: (code: string, detail: string) => new Problem(409, code, 'Conflict', detail),
  locked: (until: Date) =>
    new Problem(
      423,
      'ACCOUNT_LOCKED',
      'Account temporarily locked',
      `Too many failed attempts. Try again after ${until.toISOString()}.`,
    ),
};
