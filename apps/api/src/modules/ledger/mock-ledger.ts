import { randomUUID } from 'node:crypto';
import type { OrgCode } from '../../generated/prisma/client';
import { LedgerPort, LedgerRuleError, LedgerUnavailable, type Submitted } from './ports';

/** Shape shared with the Go chaincode (blockchain/fabric/chaincode/lawvault/core). */
export interface LedgerEvidence {
  id: string;
  caseCode: string;
  sha256: string;
  holderOrg: OrgCode;
  holderUserId?: string;
  status: string;
  legalHold: boolean;
  duplicateOf?: string;
  seq: number;
  pending?: { seq: number; toOrg: OrgCode; toUserId?: string; kind: 'TRANSFER' | 'COURT' };
  txId: string;
  [k: string]: unknown;
}

export interface LedgerEvent {
  evidenceId: string;
  seq: number;
  type: string;
  actorOrg: OrgCode;
  actorUserId: string;
  actorRole: string;
  fromOrg?: OrgCode;
  toOrg?: OrgCode;
  toUserId?: string;
  reason?: string;
  refSeq?: number;
  result?: string;
  computedSha256?: string;
  txId: string;
  at: string;
}

export interface LedgerReceipt {
  evidence: LedgerEvidence;
  event: LedgerEvent;
}

type Req = Record<string, unknown> & {
  idempotencyKey: string;
  actor: { userId: string; role: string };
  evidenceId?: string;
};

const fail = (code: string, msg: string) => new LedgerRuleError(code, msg);

/**
 * In-process ledger for tests and Fabric-less dev. Implements the rules the API relies on with the chaincode's error
 * codes; the Go chaincode tests remain the authority on ledger behaviour. `down` simulates an unreachable network.
 */
export class MockLedger extends LedgerPort {
  down = false;
  private block = 0n;
  private readonly evidence = new Map<string, LedgerEvidence>();
  private readonly events = new Map<string, LedgerEvent[]>();
  private readonly idem = new Map<string, string>();
  private readonly devices = new Map<string, { id: string; org: OrgCode; revoked: boolean }>();

  submit(org: OrgCode, fn: string, arg: string): Promise<Submitted> {
    if (this.down) return Promise.reject(new LedgerUnavailable('mock ledger is down'));
    const req = JSON.parse(arg) as Req;
    const prev = this.idem.get(req.idempotencyKey);
    const txId = randomUUID().replaceAll('-', '');
    if (prev) return Promise.resolve({ payload: prev, txId, blockNumber: this.block });
    try {
      const out = JSON.stringify(this.apply(org, fn, req, txId));
      this.idem.set(req.idempotencyKey, out);
      this.block += 1n;
      return Promise.resolve({ payload: out, txId, blockNumber: this.block });
    } catch (e) {
      return Promise.reject(e as Error);
    }
  }

  evaluate(_org: OrgCode, fn: string, arg: string): Promise<string> {
    if (this.down) return Promise.reject(new LedgerUnavailable('mock ledger is down'));
    const e = this.evidence.get(arg);
    if (!e) return Promise.reject(fail('NOT_FOUND', `evidence ${arg} is not registered`));
    if (fn === 'GetEvidence') return Promise.resolve(JSON.stringify(e));
    if (fn === 'GetEvidenceHistory')
      return Promise.resolve(JSON.stringify({ evidence: e, events: this.events.get(arg) ?? [] }));
    return Promise.reject(fail('INVALID', `unknown query ${fn}`));
  }

  private apply(org: OrgCode, fn: string, r: Req, txId: string): LedgerReceipt {
    if (fn === 'RegisterDevice' || fn === 'RevokeDevice') return this.device(org, fn, r, txId);
    if (fn === 'RegisterEvidence') {
      if (org === 'COURT') throw fail('FORBIDDEN_MSP', 'only Police or FSL may register evidence');
      if (r.source === 'DEVICE_SIGNED') {
        if (!r.deviceId || !r.manifestSha256)
          throw fail('INVALID', 'DEVICE_SIGNED evidence needs deviceId and manifestSha256');
        const d = this.devices.get(String(r.deviceId));
        if (!d || d.revoked)
          throw fail(
            'DEVICE_NOT_TRUSTED',
            `device ${String(r.deviceId)} is not registered or is revoked`,
          );
      }
      const id = String(r.id);
      if (this.evidence.has(id))
        throw fail('ALREADY_REGISTERED', `evidence ${id} is already registered`);
      const dup = [...this.evidence.values()].find(
        (x) => x.sha256 === r.sha256 && x.caseCode === r.caseCode,
      );
      const e: LedgerEvidence = {
        ...r,
        id,
        caseCode: String(r.caseCode),
        sha256: String(r.sha256),
        holderOrg: org,
        holderUserId: r.actor.userId,
        status: 'IN_CUSTODY',
        legalHold: false,
        ...(dup ? { duplicateOf: dup.id } : {}),
        seq: 0,
        txId,
      };
      this.evidence.set(id, e);
      return this.append(e, org, r, txId, { type: 'REGISTERED', toOrg: org });
    }
    const e = this.evidence.get(String(r.evidenceId));
    if (!e) throw fail('NOT_FOUND', `evidence ${String(r.evidenceId)} is not registered`);
    const holder = () => {
      if (e.holderOrg !== org)
        throw fail('NOT_HOLDER', `only the holder organisation (${e.holderOrg}) may do this`);
    };
    const pendingFor = (kind: 'TRANSFER' | 'COURT') => {
      if (e.pending?.kind !== kind) throw fail('BAD_STATE', `no pending ${kind}`);
      if (r.transferSeq !== e.pending.seq)
        throw fail('STALE', `pending step is seq ${e.pending.seq}`);
      if (e.pending.toOrg !== org)
        throw fail('NOT_RECIPIENT', `only ${e.pending.toOrg} may answer this step`);
      return e.pending;
    };
    switch (fn) {
      case 'InitiateTransfer': {
        holder();
        if (e.status !== 'IN_CUSTODY') throw fail('BAD_STATE', `evidence is ${e.status}`);
        const toOrg = r.toOrg as OrgCode;
        const toUserId = r.toUserId as string | undefined;
        if (toOrg === e.holderOrg && (!toUserId || toUserId === e.holderUserId))
          throw fail(
            'INVALID',
            'a transfer inside the holder organisation needs a different toUserId',
          );
        e.status = 'TRANSFER_PENDING';
        e.pending = { seq: e.seq + 1, toOrg, ...(toUserId ? { toUserId } : {}), kind: 'TRANSFER' };
        return this.append(e, org, r, txId, {
          type: 'TRANSFER_INITIATED',
          fromOrg: e.holderOrg,
          toOrg,
          ...(toUserId ? { toUserId } : {}),
          reason: String(r.reason),
        });
      }
      case 'AcceptTransfer': {
        const p = pendingFor('TRANSFER');
        if (p.toUserId && p.toUserId !== r.actor.userId)
          throw fail('NOT_RECIPIENT', 'this transfer is addressed to another user');
        const from = e.holderOrg;
        Object.assign(e, { holderOrg: org, holderUserId: r.actor.userId, status: 'IN_CUSTODY' });
        delete e.pending;
        return this.append(e, org, r, txId, {
          type: 'TRANSFER_ACCEPTED',
          fromOrg: from,
          toOrg: org,
          toUserId: r.actor.userId,
          refSeq: p.seq,
        });
      }
      case 'RejectTransfer': {
        const p = pendingFor('TRANSFER');
        e.status = 'IN_CUSTODY';
        delete e.pending;
        return this.append(e, org, r, txId, {
          type: 'TRANSFER_REJECTED',
          fromOrg: e.holderOrg,
          toOrg: org,
          reason: String(r.reason),
          refSeq: p.seq,
        });
      }
      case 'CancelTransfer': {
        holder();
        if (e.pending?.kind !== 'TRANSFER' || r.transferSeq !== e.pending.seq)
          throw fail('STALE', 'no matching pending transfer');
        const p = e.pending;
        e.status = 'IN_CUSTODY';
        delete e.pending;
        return this.append(e, org, r, txId, {
          type: 'TRANSFER_CANCELLED',
          fromOrg: org,
          toOrg: p.toOrg,
          refSeq: p.seq,
          ...(r.reason ? { reason: String(r.reason) } : {}),
        });
      }
      case 'RecordIntegrityCheck': {
        holder();
        if (r.result === 'PASS' && r.computedSha256 !== e.sha256)
          throw fail('INVALID', 'a PASS must report the registered hash');
        return this.append(e, org, r, txId, {
          type: r.result === 'FAIL' ? 'INTEGRITY_FAILED' : 'INTEGRITY_VERIFIED',
          result: String(r.result),
          computedSha256: String(r.computedSha256),
        });
      }
      default:
        throw fail('INVALID', `mock ledger does not implement ${fn}`);
    }
  }

  /** Device registry (chaincode registry.go). Returns the device record, not an evidence receipt. */
  private device(org: OrgCode, fn: string, r: Req, txId: string): LedgerReceipt {
    const id = String(r.id);
    if (org === 'COURT') throw fail('FORBIDDEN_MSP', 'only Police or FSL register capture devices');
    const d = this.devices.get(id);
    if (fn === 'RegisterDevice') {
      if (d) throw fail('ALREADY_EXISTS', `device ${id} already exists`);
      this.devices.set(id, { id, org, revoked: false });
    } else {
      if (!d) throw fail('NOT_FOUND', `device ${id} not found`);
      if (d.org !== org)
        throw fail('FORBIDDEN_MSP', 'only the registering organisation may revoke');
      if (d.revoked) throw fail('BAD_STATE', 'device already revoked');
      d.revoked = true;
    }
    return { ...this.devices.get(id), txId } as unknown as LedgerReceipt;
  }

  private append(
    e: LedgerEvidence,
    org: OrgCode,
    r: Req,
    txId: string,
    ev: Partial<LedgerEvent> & { type: string },
  ): LedgerReceipt {
    e.seq += 1;
    e.txId = txId;
    const event: LedgerEvent = {
      ...ev,
      evidenceId: e.id,
      seq: e.seq,
      actorOrg: org,
      actorUserId: r.actor.userId,
      actorRole: r.actor.role,
      txId,
      at: new Date().toISOString(),
    };
    this.events.set(e.id, [...(this.events.get(e.id) ?? []), event]);
    return { evidence: structuredClone(e), event };
  }
}
