import { Injectable, Logger } from '@nestjs/common';
import { config } from '../../common/config';
import { Problem, problems } from '../../common/problem';
import { PrismaService } from '../../infra/prisma.service';
import type { Actor } from '../../policy/policy';
import { AuditService } from '../audit/audit.service';
import { actorFields, CaseAccess, evidenceShared, type Meta } from '../cases/case-access.service';
import { LedgerPort } from '../ledger/ports';
import { DossierSigner } from '../dossier/ports';
import { AnchorService } from '../anchoring/anchor.service';
import { QrService } from './qr.service';

const invalid = () =>
  new Problem(
    404,
    'TOKEN_INVALID',
    'Not a valid LawVault code',
    'This code is not genuine or no longer refers to a record.',
  );

@Injectable()
export class VerificationService {
  private readonly log = new Logger(VerificationService.name);

  constructor(
    private readonly db: PrismaService,
    private readonly access: CaseAccess,
    private readonly audit: AuditService,
    private readonly qr: QrService,
    private readonly ledger: LedgerPort,
    private readonly dossierKey: DossierSigner,
    private readonly anchors: AnchorService,
  ) {}

  async issue(actor: Actor, id: string, meta: Meta) {
    const ev = await this.db.evidence.findUnique({ where: { id } });
    if (!ev) throw problems.notFound('Evidence');
    const { ctx } = await this.access.load(actor, ev.caseId);
    const target = { resourceType: 'Evidence', resourceId: ev.id, caseId: ev.caseId };
    await this.access.enforce(
      actor,
      'evidence.viewMeta',
      {
        ...ctx,
        sharedWithActor: !!ctx.sharedWithActor || evidenceShared(actor, ev),
        sensitivity: ev.sensitivity,
      },
      target,
      meta,
    );
    if (!ev.registeredTxId)
      throw new Problem(
        409,
        'NOT_ON_LEDGER',
        'Not on the ledger yet',
        'A QR code can be issued once the item is registered.',
      );
    const token = this.qr.issue('ev', ev.id, ev.sha256);
    await this.audit.record({
      ...actorFields(actor),
      action: 'evidence.issueQr',
      ...target,
      result: 'ALLOW',
      ...meta,
    });
    return { token, url: `${config().VERIFY_BASE_URL.replace(/\/$/, '')}/v/${token}` };
  }

  async keys() {
    const dossier = await this.dossierKey.publicKey();
    return {
      keys: [
        {
          kid: this.qr.kid,
          alg: 'Ed25519' as const,
          publicKey: this.qr.publicRaw.toString('base64url'),
          use: 'qr' as const,
        },
        { ...dossier, alg: 'Ed25519' as const, use: 'dossier' as const },
      ],
    };
  }

  /** Public: registered facts only, re-checked against the ledger record (spec §15.4). */
  async verify(token: string) {
    const p = this.qr.check(token);
    if (!p || p.t !== 'ev') throw invalid();
    const ev = await this.db.evidence.findUnique({ where: { id: p.id } });
    if (!ev || !ev.sha256.startsWith(p.h)) throw invalid();
    let ledger: {
      state: 'CONFIRMED' | 'DIFFERS' | 'UNAVAILABLE' | 'NOT_REGISTERED';
      txId: string | null;
    } = {
      state: 'NOT_REGISTERED',
      txId: null,
    };
    if (ev.registeredTxId) {
      try {
        const rec = JSON.parse(await this.ledger.evaluate('POLICE', 'GetEvidence', ev.id)) as {
          sha256?: string;
          txId?: string;
        };
        ledger = {
          state: rec.sha256 === ev.sha256 ? 'CONFIRMED' : 'DIFFERS',
          txId: ev.registeredTxId,
        };
      } catch (e) {
        this.log.warn(`public verify: ledger read failed (${(e as Error).name})`);
        ledger = { state: 'UNAVAILABLE', txId: ev.registeredTxId };
      }
    }
    const [events, last] = await Promise.all([
      this.db.custodyEvent.count({ where: { evidenceId: ev.id } }),
      this.db.integrityCheck.findFirst({
        where: { evidenceId: ev.id },
        orderBy: { checkedAt: 'desc' },
      }),
    ]);
    return {
      kind: 'EVIDENCE' as const,
      code: ev.code,
      mediaType: ev.mediaType,
      sizeBytes: Number(ev.sizeBytes),
      sha256: ev.sha256,
      registeredAt: ev.registeredAt?.toISOString() ?? null,
      ledger,
      custodyEventCount: events,
      lastIntegrityCheck: last
        ? { result: last.result, checkedAt: last.checkedAt.toISOString() }
        : null,
      integrity: ev.integrity,
      anchor: await this.anchors.proofForEvidence(ev.id),
    };
  }
}
