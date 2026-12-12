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
  approvalId?: string;
  txId: string;
  at: string;
}

/** Chaincode approval.go Approval. */
export interface LedgerApproval {
  id: string;
  kind: 'TRANSFER' | 'LEGAL_HOLD_SET' | 'LEGAL_HOLD_RELEASE' | 'DISPOSITION' | 'SEALED_ACCESS';
  evidenceId: string;
  requesterId: string;
  requesterOrg: OrgCode;
  toOrg?: OrgCode;
  reason: string;
  required: number;
  decisions: Array<{ userId: string; decision: 'APPROVE' | 'REJECT'; note?: string; at: string }>;
  status: 'PENDING' | 'APPROVED' | 'REJECTED' | 'CANCELLED' | 'EXECUTED';
  createdAt: string;
  expiresAt: string;
  executedSeq?: number;
  txId: string;
}

export interface LedgerReceipt {
  evidence: LedgerEvidence;
  event: LedgerEvent;
  approval?: LedgerApproval;
}

export const APPROVAL_TTL_MS = 72 * 3600 * 1000;
const APPROVER_ROLE = 'SUPERVISOR';

type Req = Record<string, unknown> & {
  idempotencyKey: string;
  actor: { userId: string; role: string };
  evidenceId?: string;
};

const fail = (code: string, msg: string) => new LedgerRuleError(code, msg);
// Chaincode validate.go patterns.
const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/;
const SHA256 = /^[0-9a-f]{64}$/;
const CASE_CODE = /^LV-CASE-\d{4}-\d{4,}$/;
const ID = /^[A-Za-z0-9._:-]{1,100}$/;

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
  private readonly approvals = new Map<string, LedgerApproval>();
  /** Write-once registry records (chaincode registry.go putNew), keyed "TYPE:id". */
  private readonly records = new Map<string, Record<string, unknown>>();
  /** Test clock offset (ms) so expiry can be exercised. */
  clockSkewMs = 0;
  private now = () => new Date(Date.now() + this.clockSkewMs);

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
    if (fn === 'GetDossier' || fn === 'GetAnchor' || fn === 'GetAuditBatch') {
      const type = { GetDossier: 'DOSSIER', GetAnchor: 'ANCHOR', GetAuditBatch: 'AUDITBATCH' }[fn];
      const rec = this.records.get(`${type}:${arg}`);
      return rec
        ? Promise.resolve(JSON.stringify(rec))
        : Promise.reject(fail('NOT_FOUND', `${type} ${arg} not found`));
    }
    const e = this.evidence.get(arg);
    if (!e) return Promise.reject(fail('NOT_FOUND', `evidence ${arg} is not registered`));
    if (fn === 'GetEvidence') return Promise.resolve(JSON.stringify(e));
    if (fn === 'GetEvidenceHistory')
      return Promise.resolve(JSON.stringify({ evidence: e, events: this.events.get(arg) ?? [] }));
    return Promise.reject(fail('INVALID', `unknown query ${fn}`));
  }

  private apply(org: OrgCode, fn: string, r: Req, txId: string): LedgerReceipt {
    if (fn === 'RegisterDevice' || fn === 'RevokeDevice') return this.device(org, fn, r, txId);
    if (fn === 'RegisterDossier') return this.dossier(org, r, txId);
    if (fn === 'RecordAnchor') return this.anchor(org, r, txId);
    if (fn === 'RecordAuditBatch') return this.auditBatch(org, r, txId);
    if (fn === 'CreateApproval' || fn === 'DecideApproval' || fn === 'CancelApproval')
      return { approval: this.approval(org, fn, r, txId) } as unknown as LedgerReceipt;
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
        const a =
          toOrg !== e.holderOrg && e.holderOrg === 'POLICE' && r.actor.role !== APPROVER_ROLE
            ? this.consume(r, e, 'TRANSFER', txId)
            : undefined;
        e.status = 'TRANSFER_PENDING';
        e.pending = { seq: e.seq + 1, toOrg, ...(toUserId ? { toUserId } : {}), kind: 'TRANSFER' };
        return this.withApproval(
          this.append(e, org, r, txId, {
            type: 'TRANSFER_INITIATED',
            fromOrg: e.holderOrg,
            toOrg,
            ...(toUserId ? { toUserId } : {}),
            reason: String(r.reason),
          }),
          a,
        );
      }
      case 'SetLegalHold': {
        holder();
        if (e.legalHold) throw fail('BAD_STATE', 'legal hold is already set');
        const a =
          r.actor.role !== APPROVER_ROLE ? this.consume(r, e, 'LEGAL_HOLD_SET', txId) : undefined;
        e.legalHold = true;
        return this.withApproval(
          this.append(e, org, r, txId, { type: 'LEGAL_HOLD_SET', reason: String(r.reason) }),
          a,
        );
      }
      case 'ReleaseLegalHold': {
        holder();
        if (!e.legalHold) throw fail('BAD_STATE', 'no legal hold is set');
        const a = this.consume(r, e, 'LEGAL_HOLD_RELEASE', txId);
        e.legalHold = false;
        return this.withApproval(
          this.append(e, org, r, txId, { type: 'LEGAL_HOLD_RELEASED', reason: String(r.reason) }),
          a,
        );
      }
      case 'DisposeEvidence': {
        holder();
        if (e.legalHold) throw fail('LEGAL_HOLD', 'evidence under legal hold cannot be disposed');
        if (e.status !== 'IN_CUSTODY') throw fail('BAD_STATE', `evidence is ${e.status}`);
        const a = this.consume(r, e, 'DISPOSITION', txId);
        e.status = 'DISPOSED';
        return this.withApproval(
          this.append(e, org, r, txId, { type: 'DISPOSED', reason: String(r.reason) }),
          a,
        );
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
      case 'RecordRecovery': {
        holder();
        if (typeof r.reason !== 'string' || !r.reason.trim() || r.reason.length > 1000)
          throw fail('INVALID', 'reason is required');
        if (!SHA256.test(String(r.computedSha256)))
          throw fail('INVALID', 'computedSha256 is malformed');
        return this.append(e, org, r, txId, {
          type: 'RECOVERED_FROM_REPLICA',
          reason: r.reason,
          result: 'PASS',
          computedSha256: String(r.computedSha256),
        });
      }
      default:
        throw fail('INVALID', `mock ledger does not implement ${fn}`);
    }
  }

  /** Approval contract (chaincode approval.go), same rules and codes. */
  private approval(org: OrgCode, fn: string, r: Req, txId: string): LedgerApproval {
    const load = () => {
      const a = this.approvals.get(String(r.approvalId));
      if (!a) throw fail('NOT_FOUND', `approval ${String(r.approvalId)} does not exist`);
      return a;
    };
    const save = (a: LedgerApproval) => {
      a.txId = txId;
      this.approvals.set(a.id, a);
      return structuredClone(a);
    };
    if (fn === 'CreateApproval') {
      const kind = r.kind as LedgerApproval['kind'];
      const reason = String(r.reason ?? '');
      if (!reason) throw fail('INVALID', 'reason is required');
      const e = this.evidence.get(String(r.evidenceId));
      if (!e) throw fail('NOT_FOUND', `evidence ${String(r.evidenceId)} is not registered`);
      if (kind !== 'SEALED_ACCESS' && e.holderOrg !== org)
        throw fail('NOT_HOLDER', `only the holder organisation (${e.holderOrg}) may do this`);
      if (kind === 'TRANSFER' && (!r.toOrg || r.toOrg === e.holderOrg))
        throw fail('INVALID', 'a transfer approval is for another organisation');
      if (kind === 'LEGAL_HOLD_SET' && e.legalHold)
        throw fail('BAD_STATE', 'legal hold is already set');
      if (kind === 'LEGAL_HOLD_RELEASE' && !e.legalHold)
        throw fail('BAD_STATE', 'no legal hold is set');
      if (kind === 'DISPOSITION' && e.legalHold)
        throw fail('LEGAL_HOLD', 'evidence under legal hold cannot be disposed');
      const id = String(r.id);
      if (this.approvals.has(id)) throw fail('ALREADY_EXISTS', `approval ${id} already exists`);
      // Policy may raise the approver count (max 5) and shorten validity (1..72 h); never lower the floor.
      const floor = kind === 'DISPOSITION' ? 2 : 1;
      const asked = Number(r.required ?? 0);
      const ttlHours = Number(r.ttlHours ?? 0);
      if (!Number.isInteger(asked) || asked < 0 || asked > 5)
        throw fail('INVALID', 'required must be 0..5');
      if (
        ttlHours !== 0 &&
        (!Number.isInteger(ttlHours) || ttlHours < 1 || ttlHours * 3600_000 > APPROVAL_TTL_MS)
      )
        throw fail('INVALID', 'ttlHours must be 1..72');
      const now = this.now();
      return save({
        id,
        kind,
        evidenceId: e.id,
        requesterId: r.actor.userId,
        requesterOrg: org,
        ...(kind === 'TRANSFER' ? { toOrg: r.toOrg as OrgCode } : {}),
        reason,
        required: Math.max(floor, asked),
        decisions: [],
        status: 'PENDING',
        createdAt: now.toISOString(),
        expiresAt: new Date(
          now.getTime() + (ttlHours ? ttlHours * 3600_000 : APPROVAL_TTL_MS),
        ).toISOString(),
        txId,
      });
    }
    const a = load();
    if (fn === 'CancelApproval') {
      if (a.requesterId !== r.actor.userId)
        throw fail('NOT_REQUESTER', 'only the requester may cancel');
      if (a.status !== 'PENDING' && a.status !== 'APPROVED')
        throw fail('BAD_STATE', `approval is ${a.status}`);
      a.status = 'CANCELLED';
      return save(a);
    }
    const decision = r.decision as 'APPROVE' | 'REJECT';
    const note = r.note ? String(r.note) : undefined;
    if (decision === 'REJECT' && !note) throw fail('INVALID', 'note is required');
    if (a.status !== 'PENDING') throw fail('BAD_STATE', `approval is ${a.status}`);
    if (this.now() >= new Date(a.expiresAt))
      throw fail('EXPIRED', `approval expired at ${a.expiresAt}`);
    if (r.actor.role !== APPROVER_ROLE)
      throw fail('FORBIDDEN_ROLE', 'only a supervisor may decide');
    if (org !== a.requesterOrg)
      throw fail('FORBIDDEN_MSP', `only ${a.requesterOrg} supervisors may decide`);
    if (r.actor.userId === a.requesterId)
      throw fail('SELF_APPROVAL', 'the requester cannot decide their own request');
    if (a.decisions.some((d) => d.userId === r.actor.userId))
      throw fail('DUPLICATE_APPROVER', 'this approver has already decided');
    a.decisions.push({
      userId: r.actor.userId,
      decision,
      ...(note ? { note } : {}),
      at: this.now().toISOString(),
    });
    if (decision === 'REJECT') a.status = 'REJECTED';
    else if (a.decisions.filter((d) => d.decision === 'APPROVE').length >= a.required)
      a.status = 'APPROVED';
    return save(a);
  }

  /** Checks an approved, unexpired request covers this step and marks it executed (chaincode consume). */
  private consume(
    r: Req,
    e: LedgerEvidence,
    kind: LedgerApproval['kind'],
    txId: string,
  ): LedgerApproval {
    if (!r.approvalId)
      throw fail('APPROVAL_REQUIRED', `this step needs an approved ${kind} request`);
    const a = this.approvals.get(String(r.approvalId));
    if (!a) throw fail('NOT_FOUND', `approval ${String(r.approvalId)} does not exist`);
    if (a.kind !== kind || a.evidenceId !== e.id)
      throw fail('APPROVAL_MISMATCH', `approval ${a.id} does not cover this step`);
    if (a.status !== 'APPROVED') throw fail('APPROVAL_REQUIRED', `approval is ${a.status}`);
    if (kind === 'TRANSFER' && a.toOrg !== r.toOrg)
      throw fail('APPROVAL_MISMATCH', `approval is for a transfer to ${String(a.toOrg)}`);
    if (this.now() >= new Date(a.expiresAt))
      throw fail('EXPIRED', `approval expired at ${a.expiresAt}`);
    a.status = 'EXECUTED';
    a.executedSeq = e.seq + 1;
    a.txId = txId;
    return a;
  }

  private withApproval(rec: LedgerReceipt, a: LedgerApproval | undefined): LedgerReceipt {
    if (!a) return rec;
    rec.event.approvalId = a.id;
    return { ...rec, approval: structuredClone(a) };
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

  /** RegisterDossier (chaincode registry.go): same field checks, write-once by id. */
  private dossier(org: OrgCode, r: Req, txId: string): LedgerReceipt {
    const id = String(r.id);
    if (!ID.test(id)) throw fail('INVALID', 'id is malformed');
    if (this.records.has(`DOSSIER:${id}`))
      throw fail('ALREADY_REGISTERED', `DOSSIER ${id} already exists`);
    if (!CASE_CODE.test(String(r.caseCode))) throw fail('INVALID', 'caseCode is malformed');
    for (const f of ['pdfSha256', 'manifestSha256'] as const)
      if (!SHA256.test(String(r[f]))) throw fail('INVALID', `${f} is malformed`);
    const gv = String(r.generatorVersion ?? '');
    if (!gv || gv.length > 50) throw fail('INVALID', 'generatorVersion is required');
    const ids = r.evidenceIds;
    if (!Array.isArray(ids) || ids.length === 0 || ids.length > 1000)
      throw fail('INVALID', 'evidenceIds must hold 1 to 1000 ids');
    if (!ids.every((x) => typeof x === 'string' && UUID.test(x)))
      throw fail('INVALID', 'evidenceId is malformed');
    const rec = {
      docType: 'dossier',
      id,
      caseCode: r.caseCode,
      pdfSha256: r.pdfSha256,
      manifestSha256: r.manifestSha256,
      evidenceIds: ids,
      generatorVersion: gv,
      org,
      registeredAt: this.now().toISOString(),
      txId,
    };
    this.records.set(`DOSSIER:${id}`, rec);
    return structuredClone(rec) as unknown as LedgerReceipt;
  }

  /** RecordAuditBatch (chaincode registry.go): write-once audit-log root over a seq range. */
  private auditBatch(org: OrgCode, r: Req, txId: string): LedgerReceipt {
    const id = String(r.id);
    if (!ID.test(id)) throw fail('INVALID', 'id is malformed');
    if (this.records.has(`AUDITBATCH:${id}`))
      throw fail('ALREADY_REGISTERED', `AUDITBATCH ${id} already exists`);
    const from = Number(r.fromSeq ?? 0);
    const to = Number(r.toSeq ?? 0);
    if (from < 1 || to < from) throw fail('INVALID', 'fromSeq..toSeq is not a range');
    if (!SHA256.test(String(r.merkleRoot))) throw fail('INVALID', 'merkleRoot is malformed');
    const rec = {
      docType: 'auditBatch',
      id,
      fromSeq: from,
      toSeq: to,
      merkleRoot: r.merkleRoot,
      org,
      txId,
      at: this.now().toISOString(),
    };
    this.records.set(`AUDITBATCH:${id}`, rec);
    return structuredClone(rec) as unknown as LedgerReceipt;
  }

  /** RecordAnchor (chaincode registry.go): write-once public-anchor record. */
  private anchor(org: OrgCode, r: Req, txId: string): LedgerReceipt {
    const id = String(r.id);
    if (!ID.test(id)) throw fail('INVALID', 'id is malformed');
    if (this.records.has(`ANCHOR:${id}`))
      throw fail('ALREADY_REGISTERED', `ANCHOR ${id} already exists`);
    if (!SHA256.test(String(r.merkleRoot))) throw fail('INVALID', 'merkleRoot is malformed');
    if (r.network !== 'POLYGON_AMOY' && r.network !== 'OTS')
      throw fail('INVALID', 'network is not allowed');
    if (r.network === 'POLYGON_AMOY' && !/^0x[0-9a-f]{64}$/.test(String(r.externalTxHash)))
      throw fail('INVALID', 'externalTxHash is malformed');
    const n = (k: string) => Number(r[k] ?? 0);
    if (n('batchId') < 1 || n('eventCount') < 1 || n('toBlock') < n('fromBlock'))
      throw fail('INVALID', 'batchId, eventCount or block range is out of bounds');
    const rec = {
      docType: 'anchor',
      id,
      batchId: n('batchId'),
      fromBlock: n('fromBlock'),
      toBlock: n('toBlock'),
      eventCount: n('eventCount'),
      merkleRoot: r.merkleRoot,
      network: r.network,
      externalTxHash: r.externalTxHash ?? '',
      org,
      recordedAt: this.now().toISOString(),
      txId,
    };
    this.records.set(`ANCHOR:${id}`, rec);
    return structuredClone(rec) as unknown as LedgerReceipt;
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
