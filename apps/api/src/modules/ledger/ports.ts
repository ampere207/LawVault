import type { OrgCode } from '../../generated/prisma/client';

export interface Submitted {
  /** JSON returned by the chaincode function. */
  payload: string;
  txId: string;
  blockNumber: bigint | null;
}

/** Spec §7.3 LedgerPort: submit as an org's app identity, or evaluate (read-only). */
export abstract class LedgerPort {
  abstract submit(org: OrgCode, fn: string, arg: string): Promise<Submitted>;
  abstract evaluate(org: OrgCode, fn: string, arg: string): Promise<string>;
  close(): Promise<void> {
    return Promise.resolve();
  }
}

/** The chaincode refused deterministically (bad state, wrong org, invalid input): retrying cannot help. */
export class LedgerRuleError extends Error {
  constructor(
    readonly code: string,
    message: string,
  ) {
    super(message);
    this.name = 'LedgerRuleError';
  }
}

/** The ledger could not be reached or the outcome is unknown: safe to retry (idempotency key). */
export class LedgerUnavailable extends Error {
  override name = 'LedgerUnavailable';
}

const RULE = /\b([A-Z][A-Z_]{2,}): ([^\n"]+)/;

/** Chaincode rule errors read "CODE: message"; find one in an error's text and details. */
export function ruleErrorIn(text: string): LedgerRuleError | null {
  const m = RULE.exec(text);
  return m?.[1] && m[2] ? new LedgerRuleError(m[1], m[2].trim()) : null;
}
