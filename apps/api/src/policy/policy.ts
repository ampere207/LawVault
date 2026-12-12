/**
 * Authorization policy (spec §11.3). Pure function: no I/O, so the full role × action × relation matrix can be
 * tested exhaustively. Services load the resource, build a {@link ResourceCtx}, and call {@link can}; the global
 * guard calls it for coarse checks. A DENY is always explained by a stable reason code and is audited by callers.
 */

export const ROLES = [
  'FIELD_OFFICER',
  'INVESTIGATOR',
  'FORENSIC_ANALYST',
  'SUPERVISOR',
  'LEGAL_REVIEWER',
  'SYSTEM_ADMIN',
] as const;
export type Role = (typeof ROLES)[number];

export type OrgCode = 'POLICE' | 'FSL' | 'COURT';
export type Sensitivity = 'NORMAL' | 'RESTRICTED' | 'SEALED';

export const ACTIONS = [
  'case.create',
  'case.view',
  'caseMembers.manage',
  'evidence.upload',
  'evidence.viewMeta',
  'evidence.viewContent',
  'evidence.download',
  'custody.initiateTransfer',
  'custody.accept',
  'approval.decide',
  'legalHold.set',
  'legalHold.release',
  'evidence.dispose',
  'task.manage',
  'task.complete',
  'analysis.run',
  'correlation.review',
  'dossier.generate',
  'dossier.view',
  'sec63.partA',
  'sec63.partB',
  'copilot.query',
  'users.manage',
  'devices.manage',
  'audit.view',
  'anchor.view',
  'anchor.run',
  'resilience.view',
  'resilience.operate',
  'resilience.approveRecovery',
  'alert.view',
  'alert.ack',
  'alert.run',
  'insider.run',
  'insider.review',
  'approvalPolicy.view',
  'approvalPolicy.manage',
  'malware.review',
] as const;
export type Action = (typeof ACTIONS)[number];

export interface Actor {
  userId: string;
  org: OrgCode;
  roles: readonly Role[];
  status: 'ACTIVE' | 'SUSPENDED' | 'REVOKED';
  /** Session completed TOTP MFA (spec §11.2: mandatory for all roles). */
  mfa: boolean;
}

/** Facts about the target resource, loaded by the calling service. Absent = false/unknown. */
export interface ResourceCtx {
  /** Actor is an active CaseMember of the case. */
  isCaseMember?: boolean;
  /** Actor is the case lead. */
  isCaseLead?: boolean;
  /** Case belongs to the actor's org (supervisors act org-wide). */
  caseInActorOrg?: boolean;
  /** Evidence/dossier transferred or shared to the actor's org AND the actor is assigned to it. */
  sharedWithActor?: boolean;
  /** Field officer is assigned to the case (or a task in it). */
  isAssigned?: boolean;
  /** Actor is the officer a field task is assigned to. */
  isTaskAssignee?: boolean;
  /** Evidence was captured by the actor. */
  isOwnCapture?: boolean;
  /** For uploads: the org the new item originates from. */
  originOrg?: OrgCode;
  sensitivity?: Sensitivity;
  /** An APPROVED, unexpired approval request covers this exact action + resource for this actor. */
  approvalGranted?: boolean;
  /** For approval decisions: who created the request. */
  requesterId?: string;
  /** For custody accept: actor (or actor's org, with assignment) is the named recipient. */
  isRecipient?: boolean;
  /** For transfers: destination org. */
  toOrg?: OrgCode;
  /** Free-text justification (downloads of originals need one). */
  reason?: string;
  /** For audit queries. */
  auditScope?: 'own' | 'case' | 'org' | 'system';
  /** For insider-threat flags: the user whose activity was flagged. */
  subjectUserId?: string;
}

export type Requirement = 'APPROVAL' | 'MFA_STEP_UP';

export interface Decision {
  allow: boolean;
  reason: string;
  requires?: Requirement;
}

const allow = (reason = 'ALLOWED'): Decision => ({ allow: true, reason });
const deny = (reason: string): Decision => ({ allow: false, reason });
const needs = (requires: Requirement, reason: string): Decision => ({
  allow: false,
  reason,
  requires,
});

const memberOrShared = (c: ResourceCtx) => !!(c.isCaseMember || c.sharedWithActor);
const hasReason = (c: ResourceCtx) => typeof c.reason === 'string' && c.reason.trim().length >= 5;

/** Decision for a single role. `null` = this role has no permission at all for the action. */
function decideForRole(role: Role, action: Action, actor: Actor, c: ResourceCtx): Decision | null {
  // Separation of duties: the system admin never touches evidence content or case data (spec §3.2).
  if (role === 'SYSTEM_ADMIN') {
    switch (action) {
      // Public anchors (anchor.*) hold Merkle roots and chain tx hashes only, no case data (spec §9.8). Storage
      // health and recovery (resilience.*) copy ciphertext only; no content or key is involved (spec §17).
      // Alerts carry ids, codes and counts, never content (spec §11.7); scoring reads audit metadata only.
      // Approval policies are counts and durations, no case data (spec §11.4).
      case 'users.manage':
      case 'devices.manage':
      case 'anchor.view':
      case 'anchor.run':
      case 'resilience.view':
      case 'resilience.operate':
      case 'alert.view':
      case 'alert.ack':
      case 'alert.run':
      case 'insider.run':
      case 'approvalPolicy.view':
      case 'approvalPolicy.manage':
        return allow();
      case 'audit.view':
        return c.auditScope === 'system'
          ? allow('ALLOWED_SYSTEM_AUDIT_NO_CONTENT')
          : deny('AUDIT_SCOPE');
      default:
        return null;
    }
  }

  switch (action) {
    case 'case.create':
      return role === 'INVESTIGATOR' || role === 'SUPERVISOR' ? allow() : null;

    case 'case.view':
      if (role === 'FIELD_OFFICER' || role === 'INVESTIGATOR' || role === 'SUPERVISOR')
        return c.isCaseMember ? allow() : deny('NOT_CASE_MEMBER');
      if (role === 'FORENSIC_ANALYST') return memberOrShared(c) ? allow() : deny('NOT_CASE_MEMBER');
      if (role === 'LEGAL_REVIEWER') return c.sharedWithActor ? allow() : deny('NOT_SHARED');
      return null;

    case 'caseMembers.manage':
      if (role === 'INVESTIGATOR') return c.isCaseLead ? allow() : deny('NOT_CASE_LEAD');
      if (role === 'SUPERVISOR') return c.caseInActorOrg ? allow() : deny('NOT_ORG_CASE');
      return null;

    case 'evidence.upload':
      if (role === 'FIELD_OFFICER') return c.isAssigned ? allow() : deny('NOT_ASSIGNED');
      if (role === 'INVESTIGATOR' || role === 'SUPERVISOR')
        return c.isCaseMember ? allow() : deny('NOT_CASE_MEMBER');
      if (role === 'FORENSIC_ANALYST') {
        if (!memberOrShared(c)) return deny('NOT_SHARED');
        return c.originOrg === 'FSL' ? allow() : deny('FSL_ORIGIN_ONLY');
      }
      return null;

    case 'evidence.viewMeta':
      if (role === 'FIELD_OFFICER')
        return c.isOwnCapture || c.isAssigned ? allow() : deny('NOT_ASSIGNED');
      if (role === 'INVESTIGATOR' || role === 'SUPERVISOR')
        return c.isCaseMember ? allow() : deny('NOT_CASE_MEMBER');
      if (role === 'FORENSIC_ANALYST' || role === 'LEGAL_REVIEWER')
        return c.sharedWithActor ? allow() : deny('NOT_SHARED');
      return null;

    case 'evidence.viewContent': {
      const sealed = c.sensitivity === 'SEALED';
      if (role === 'FIELD_OFFICER') {
        if (sealed) return deny('SEALED');
        return c.isOwnCapture ? allow() : deny('NOT_OWN_CAPTURE');
      }
      const related =
        role === 'INVESTIGATOR' || role === 'SUPERVISOR' ? !!c.isCaseMember : !!c.sharedWithActor;
      if (!related)
        return deny(
          role === 'INVESTIGATOR' || role === 'SUPERVISOR' ? 'NOT_CASE_MEMBER' : 'NOT_SHARED',
        );
      if (sealed && !c.approvalGranted) return needs('APPROVAL', 'SEALED_NEEDS_APPROVAL');
      return allow();
    }

    case 'evidence.download': {
      if (role === 'FIELD_OFFICER') return deny('ROLE_CANNOT_DOWNLOAD');
      const related =
        role === 'INVESTIGATOR' || role === 'SUPERVISOR' ? !!c.isCaseMember : !!c.sharedWithActor;
      if (!related)
        return deny(
          role === 'INVESTIGATOR' || role === 'SUPERVISOR' ? 'NOT_CASE_MEMBER' : 'NOT_SHARED',
        );
      if (c.sensitivity === 'RESTRICTED' || c.sensitivity === 'SEALED')
        if (!c.approvalGranted) return needs('APPROVAL', `${c.sensitivity}_NEEDS_APPROVAL`);
      // Originals need a stated reason, except for court reviewers working on shared items.
      if (role !== 'LEGAL_REVIEWER' && !hasReason(c)) return deny('REASON_REQUIRED');
      return allow();
    }

    case 'custody.initiateTransfer':
      if (role === 'INVESTIGATOR') {
        if (!c.isCaseMember) return deny('NOT_CASE_MEMBER');
        const crossOrg = c.toOrg !== undefined && c.toOrg !== actor.org;
        if (crossOrg && !c.approvalGranted) return needs('APPROVAL', 'CROSS_ORG_NEEDS_APPROVAL');
        return allow();
      }
      if (role === 'FORENSIC_ANALYST') {
        if (!c.sharedWithActor) return deny('NOT_SHARED');
        return c.toOrg === 'POLICE' ? allow() : deny('FSL_RETURNS_TO_POLICE_ONLY');
      }
      if (role === 'SUPERVISOR')
        return c.caseInActorOrg || c.isCaseMember ? allow() : deny('NOT_ORG_CASE');
      return null;

    case 'custody.accept':
      if (
        role === 'FIELD_OFFICER' ||
        role === 'INVESTIGATOR' ||
        role === 'FORENSIC_ANALYST' ||
        role === 'SUPERVISOR' ||
        role === 'LEGAL_REVIEWER'
      )
        return c.isRecipient ? allow() : deny('NOT_RECIPIENT');
      return null;

    case 'approval.decide':
      if (role !== 'SUPERVISOR') return null;
      if (!c.requesterId) return deny('UNKNOWN_REQUESTER');
      return c.requesterId === actor.userId ? deny('SELF_APPROVAL_FORBIDDEN') : allow();

    case 'legalHold.set':
      if (role === 'SUPERVISOR')
        return c.caseInActorOrg || c.isCaseMember ? allow() : deny('NOT_ORG_CASE');
      if (role === 'INVESTIGATOR')
        return c.isCaseMember
          ? needs('APPROVAL', 'INVESTIGATOR_REQUESTS_HOLD')
          : deny('NOT_CASE_MEMBER');
      return null;

    case 'legalHold.release':
      if (role !== 'SUPERVISOR') return null;
      if (!(c.caseInActorOrg || c.isCaseMember)) return deny('NOT_ORG_CASE');
      return c.approvalGranted ? allow() : needs('APPROVAL', 'RELEASE_NEEDS_APPROVAL');

    // Disposition always needs a two-person approval (spec §11.4); the requester can never approve it.
    case 'evidence.dispose':
      if (role === 'INVESTIGATOR' && !c.isCaseMember) return deny('NOT_CASE_MEMBER');
      if (role === 'SUPERVISOR' && !(c.caseInActorOrg || c.isCaseMember))
        return deny('NOT_ORG_CASE');
      if (role !== 'INVESTIGATOR' && role !== 'SUPERVISOR') return null;
      return c.approvalGranted ? allow() : needs('APPROVAL', 'DISPOSITION_NEEDS_APPROVAL');

    // Field tasking (spec §18): investigators and supervisors plan; the assigned officer completes.
    case 'task.manage':
      if (role === 'INVESTIGATOR') return c.isCaseMember ? allow() : deny('NOT_CASE_MEMBER');
      if (role === 'SUPERVISOR')
        return c.caseInActorOrg || c.isCaseMember ? allow() : deny('NOT_ORG_CASE');
      return null;

    case 'task.complete':
      if (role === 'FIELD_OFFICER' || role === 'INVESTIGATOR' || role === 'SUPERVISOR')
        return c.isTaskAssignee ? allow() : deny('NOT_TASK_ASSIGNEE');
      return null;

    case 'analysis.run':
    case 'correlation.review':
      if (role === 'INVESTIGATOR' || role === 'SUPERVISOR')
        return c.isCaseMember ? allow() : deny('NOT_CASE_MEMBER');
      if (role === 'FORENSIC_ANALYST') return c.sharedWithActor ? allow() : deny('NOT_SHARED');
      return null;

    case 'dossier.generate':
      if (role === 'INVESTIGATOR' || role === 'SUPERVISOR')
        return c.isCaseMember ? allow() : deny('NOT_CASE_MEMBER');
      return null;

    case 'dossier.view':
      if (role === 'INVESTIGATOR' || role === 'SUPERVISOR')
        return c.isCaseMember ? allow() : deny('NOT_CASE_MEMBER');
      if (role === 'LEGAL_REVIEWER') return c.sharedWithActor ? allow() : deny('NOT_SHARED');
      return null;

    // BSA s.63 certificates (P3.4): Part A is prepared by the producing party (police case team), Part B by the
    // FSL expert who holds the item. LawVault stores the text; the person signs it on paper.
    case 'sec63.partA':
      if (role === 'INVESTIGATOR' || role === 'SUPERVISOR')
        return c.isCaseMember ? allow() : deny('NOT_CASE_MEMBER');
      return null;

    case 'sec63.partB':
      if (role === 'FORENSIC_ANALYST') return c.sharedWithActor ? allow() : deny('NOT_SHARED');
      return null;

    case 'copilot.query':
      if (role === 'INVESTIGATOR' || role === 'SUPERVISOR')
        return c.isCaseMember ? allow() : deny('NOT_CASE_MEMBER');
      if (role === 'FORENSIC_ANALYST' || role === 'LEGAL_REVIEWER')
        return c.sharedWithActor ? allow() : deny('NOT_SHARED');
      return null;

    case 'users.manage':
    case 'devices.manage':
      return null;

    case 'anchor.view':
      return role === 'SUPERVISOR' || role === 'LEGAL_REVIEWER' ? allow() : null;

    case 'anchor.run':
      return role === 'SUPERVISOR' ? allow() : null;

    case 'resilience.view':
    case 'resilience.operate':
      return role === 'SUPERVISOR' ? allow() : null;

    // A supervisor other than the requester (checked by the service) approves a recovery (spec §17).
    case 'resilience.approveRecovery':
      return role === 'SUPERVISOR' ? allow() : null;

    // Alerts (spec §11.7): supervisors and system admins get their org's alerts; an investigator sees only alerts
    // addressed to them as case lead (integrity, custody, divergence). The service filters by recipient and hides
    // an alert from the user it is about.
    case 'alert.view':
    case 'alert.ack':
      return role === 'SUPERVISOR' || role === 'INVESTIGATOR' ? allow() : null;
    case 'alert.run':
    case 'insider.run':
      return role === 'SUPERVISOR' ? allow() : null;

    // Insider-threat flags are reviewed by a supervisor, never by the person flagged (spec §13.7: human review).
    case 'approvalPolicy.view':
      return role === 'SUPERVISOR' ? allow() : null;

    // Re-scan an item or decide on a detection: a supervisor on the case (the same people who may see the item).
    case 'malware.review':
      if (role !== 'SUPERVISOR') return null;
      return c.isCaseMember ? allow() : deny('NOT_CASE_MEMBER');
    case 'approvalPolicy.manage':
      return null;

    case 'insider.review':
      if (role !== 'SUPERVISOR') return null;
      if (!c.subjectUserId) return deny('UNKNOWN_SUBJECT');
      return c.subjectUserId === actor.userId ? deny('SELF_REVIEW_FORBIDDEN') : allow();

    case 'audit.view':
      if (role === 'FIELD_OFFICER') return c.auditScope === 'own' ? allow() : deny('AUDIT_SCOPE');
      if (role === 'INVESTIGATOR' || role === 'FORENSIC_ANALYST')
        return c.auditScope === 'case' && memberOrShared(c) ? allow() : deny('AUDIT_SCOPE');
      if (role === 'SUPERVISOR')
        return c.auditScope === 'case' || c.auditScope === 'org' ? allow() : deny('AUDIT_SCOPE');
      return null;
  }
}

/**
 * Can `actor` perform `action` on a resource described by `ctx`?
 * With several roles, the most permissive outcome wins: allow > requires approval > deny.
 */
export function can(actor: Actor, action: Action, ctx: ResourceCtx = {}): Decision {
  if (actor.status !== 'ACTIVE') return deny('ACCOUNT_INACTIVE');
  if (!actor.mfa) return needs('MFA_STEP_UP', 'MFA_REQUIRED');

  let best: Decision | null = null;
  for (const role of actor.roles) {
    const d = decideForRole(role, action, actor, ctx);
    if (!d) continue;
    if (d.allow) return d;
    if (!best || (d.requires && !best.requires)) best = d;
  }
  return best ?? deny('ROLE_NOT_PERMITTED');
}
