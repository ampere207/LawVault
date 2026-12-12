// Exhaustive role × action × relation matrix for the spec §11.3 policy. Expectations are written out by hand
// from the spec table (not derived from the implementation). A = allow, D = deny, R = requires approval.
import { describe, expect, it } from 'vitest';
import {
  ACTIONS,
  ROLES,
  can,
  type Action,
  type Actor,
  type ResourceCtx,
  type Role,
} from './policy';

type Out = 'A' | 'D' | 'R';
//                       FO   INV  FA   SUP  LR   ADMIN
type Row = [string, ResourceCtx, [Out, Out, Out, Out, Out, Out]];

const ME = 'user-me';
const OTHER = 'user-other';

const MATRIX: Record<Action, Row[]> = {
  'case.create': [['any', {}, ['D', 'A', 'D', 'A', 'D', 'D']]],
  'case.view': [
    ['member', { isCaseMember: true }, ['A', 'A', 'A', 'A', 'D', 'D']],
    ['shared', { sharedWithActor: true }, ['D', 'D', 'A', 'D', 'A', 'D']],
    ['unrelated', {}, ['D', 'D', 'D', 'D', 'D', 'D']],
  ],
  'caseMembers.manage': [
    ['case lead', { isCaseLead: true, isCaseMember: true }, ['D', 'A', 'D', 'D', 'D', 'D']],
    ['org case', { caseInActorOrg: true }, ['D', 'D', 'D', 'A', 'D', 'D']],
    ['member only', { isCaseMember: true }, ['D', 'D', 'D', 'D', 'D', 'D']],
  ],
  'evidence.upload': [
    ['assigned FO', { isAssigned: true }, ['A', 'D', 'D', 'D', 'D', 'D']],
    ['member', { isCaseMember: true }, ['D', 'A', 'D', 'A', 'D', 'D']],
    [
      'shared, FSL origin',
      { sharedWithActor: true, originOrg: 'FSL' },
      ['D', 'D', 'A', 'D', 'D', 'D'],
    ],
    [
      'shared, POLICE origin',
      { sharedWithActor: true, originOrg: 'POLICE' },
      ['D', 'D', 'D', 'D', 'D', 'D'],
    ],
    ['unrelated', {}, ['D', 'D', 'D', 'D', 'D', 'D']],
  ],
  'evidence.viewMeta': [
    ['own capture', { isOwnCapture: true }, ['A', 'D', 'D', 'D', 'D', 'D']],
    ['assigned', { isAssigned: true }, ['A', 'D', 'D', 'D', 'D', 'D']],
    ['member', { isCaseMember: true }, ['D', 'A', 'D', 'A', 'D', 'D']],
    ['shared', { sharedWithActor: true }, ['D', 'D', 'A', 'D', 'A', 'D']],
  ],
  'evidence.viewContent': [
    [
      'NORMAL own capture',
      { sensitivity: 'NORMAL', isOwnCapture: true },
      ['A', 'D', 'D', 'D', 'D', 'D'],
    ],
    [
      'NORMAL member',
      { sensitivity: 'NORMAL', isCaseMember: true },
      ['D', 'A', 'D', 'A', 'D', 'D'],
    ],
    [
      'NORMAL shared',
      { sensitivity: 'NORMAL', sharedWithActor: true },
      ['D', 'D', 'A', 'D', 'A', 'D'],
    ],
    [
      'SEALED member, no approval',
      { sensitivity: 'SEALED', isCaseMember: true, isOwnCapture: true },
      ['D', 'R', 'D', 'R', 'D', 'D'],
    ],
    [
      'SEALED shared, no approval',
      { sensitivity: 'SEALED', sharedWithActor: true },
      ['D', 'D', 'R', 'D', 'R', 'D'],
    ],
    [
      'SEALED member, approved',
      { sensitivity: 'SEALED', isCaseMember: true, approvalGranted: true },
      ['D', 'A', 'D', 'A', 'D', 'D'],
    ],
    [
      'admin even if "member"',
      { sensitivity: 'NORMAL', isCaseMember: true, sharedWithActor: true },
      ['D', 'A', 'A', 'A', 'A', 'D'],
    ],
  ],
  'evidence.download': [
    [
      'NORMAL member + reason',
      { sensitivity: 'NORMAL', isCaseMember: true, reason: 'FSL examination' },
      ['D', 'A', 'D', 'A', 'D', 'D'],
    ],
    [
      'NORMAL member, no reason',
      { sensitivity: 'NORMAL', isCaseMember: true },
      ['D', 'D', 'D', 'D', 'D', 'D'],
    ],
    [
      'NORMAL shared + reason',
      { sensitivity: 'NORMAL', sharedWithActor: true, reason: 'court review' },
      ['D', 'D', 'A', 'D', 'A', 'D'],
    ],
    [
      'NORMAL shared, no reason',
      { sensitivity: 'NORMAL', sharedWithActor: true },
      ['D', 'D', 'D', 'D', 'A', 'D'],
    ],
    [
      'RESTRICTED member + reason',
      { sensitivity: 'RESTRICTED', isCaseMember: true, reason: 'export to FSL' },
      ['D', 'R', 'D', 'R', 'D', 'D'],
    ],
    [
      'RESTRICTED approved',
      {
        sensitivity: 'RESTRICTED',
        isCaseMember: true,
        sharedWithActor: true,
        approvalGranted: true,
        reason: 'approved export',
      },
      ['D', 'A', 'A', 'A', 'A', 'D'],
    ],
    [
      'SEALED shared + reason',
      { sensitivity: 'SEALED', sharedWithActor: true, reason: 'court review' },
      ['D', 'D', 'R', 'D', 'R', 'D'],
    ],
  ],
  'custody.initiateTransfer': [
    ['member, same org', { isCaseMember: true, toOrg: 'POLICE' }, ['D', 'A', 'D', 'A', 'D', 'D']],
    ['member, cross-org', { isCaseMember: true, toOrg: 'FSL' }, ['D', 'R', 'D', 'A', 'D', 'D']],
    [
      'member, cross-org approved',
      { isCaseMember: true, toOrg: 'FSL', approvalGranted: true },
      ['D', 'A', 'D', 'A', 'D', 'D'],
    ],
    [
      'shared, back to police',
      { sharedWithActor: true, toOrg: 'POLICE' },
      ['D', 'D', 'A', 'D', 'D', 'D'],
    ],
    ['shared, to court', { sharedWithActor: true, toOrg: 'COURT' }, ['D', 'D', 'D', 'D', 'D', 'D']],
    [
      'org case (supervisor)',
      { caseInActorOrg: true, toOrg: 'FSL' },
      ['D', 'D', 'D', 'A', 'D', 'D'],
    ],
  ],
  'custody.accept': [
    ['recipient', { isRecipient: true }, ['A', 'A', 'A', 'A', 'A', 'D']],
    ['not recipient', { isCaseMember: true }, ['D', 'D', 'D', 'D', 'D', 'D']],
  ],
  'approval.decide': [
    ["someone else's request", { requesterId: OTHER }, ['D', 'D', 'D', 'A', 'D', 'D']],
    ['own request', { requesterId: ME }, ['D', 'D', 'D', 'D', 'D', 'D']],
  ],
  'legalHold.set': [
    ['member', { isCaseMember: true }, ['D', 'R', 'D', 'A', 'D', 'D']],
    ['unrelated', {}, ['D', 'D', 'D', 'D', 'D', 'D']],
  ],
  'legalHold.release': [
    [
      'org case, no approval',
      { caseInActorOrg: true, isCaseMember: true },
      ['D', 'D', 'D', 'R', 'D', 'D'],
    ],
    [
      'org case, approved',
      { caseInActorOrg: true, approvalGranted: true },
      ['D', 'D', 'D', 'A', 'D', 'D'],
    ],
  ],
  'evidence.dispose': [
    ['member, no approval', { isCaseMember: true }, ['D', 'R', 'D', 'R', 'D', 'D']],
    [
      'member, approved',
      { isCaseMember: true, approvalGranted: true },
      ['D', 'A', 'D', 'A', 'D', 'D'],
    ],
    ['org case', { caseInActorOrg: true }, ['D', 'D', 'D', 'R', 'D', 'D']],
    ['unrelated', { approvalGranted: true }, ['D', 'D', 'D', 'D', 'D', 'D']],
  ],
  'task.manage': [
    ['member', { isCaseMember: true }, ['D', 'A', 'D', 'A', 'D', 'D']],
    ['org case', { caseInActorOrg: true }, ['D', 'D', 'D', 'A', 'D', 'D']],
    ['unrelated', {}, ['D', 'D', 'D', 'D', 'D', 'D']],
  ],
  'task.complete': [
    ['assignee', { isTaskAssignee: true }, ['A', 'A', 'D', 'A', 'D', 'D']],
    ['member, not assignee', { isCaseMember: true }, ['D', 'D', 'D', 'D', 'D', 'D']],
  ],
  'analysis.run': [
    ['member', { isCaseMember: true }, ['D', 'A', 'D', 'A', 'D', 'D']],
    ['shared', { sharedWithActor: true }, ['D', 'D', 'A', 'D', 'D', 'D']],
  ],
  'correlation.review': [
    ['member', { isCaseMember: true }, ['D', 'A', 'D', 'A', 'D', 'D']],
    ['shared', { sharedWithActor: true }, ['D', 'D', 'A', 'D', 'D', 'D']],
  ],
  'dossier.generate': [
    ['member', { isCaseMember: true }, ['D', 'A', 'D', 'A', 'D', 'D']],
    ['shared', { sharedWithActor: true }, ['D', 'D', 'D', 'D', 'D', 'D']],
  ],
  'dossier.view': [
    ['member', { isCaseMember: true }, ['D', 'A', 'D', 'A', 'D', 'D']],
    ['shared', { sharedWithActor: true }, ['D', 'D', 'D', 'D', 'A', 'D']],
  ],
  'sec63.partA': [
    ['member', { isCaseMember: true }, ['D', 'A', 'D', 'A', 'D', 'D']],
    ['shared', { sharedWithActor: true }, ['D', 'D', 'D', 'D', 'D', 'D']],
    ['unrelated', {}, ['D', 'D', 'D', 'D', 'D', 'D']],
  ],
  'sec63.partB': [
    ['member', { isCaseMember: true }, ['D', 'D', 'D', 'D', 'D', 'D']],
    ['shared', { sharedWithActor: true }, ['D', 'D', 'A', 'D', 'D', 'D']],
  ],
  'copilot.query': [
    ['member', { isCaseMember: true }, ['D', 'A', 'D', 'A', 'D', 'D']],
    ['shared', { sharedWithActor: true }, ['D', 'D', 'A', 'D', 'A', 'D']],
  ],
  'users.manage': [
    ['any', { isCaseMember: true, caseInActorOrg: true }, ['D', 'D', 'D', 'D', 'D', 'A']],
  ],
  'devices.manage': [['any', {}, ['D', 'D', 'D', 'D', 'D', 'A']]],
  'anchor.view': [['any', {}, ['D', 'D', 'D', 'A', 'A', 'A']]],
  'anchor.run': [['any', {}, ['D', 'D', 'D', 'A', 'D', 'A']]],
  'resilience.view': [['any', {}, ['D', 'D', 'D', 'A', 'D', 'A']]],
  'resilience.operate': [['any', {}, ['D', 'D', 'D', 'A', 'D', 'A']]],
  'resilience.approveRecovery': [['any', {}, ['D', 'D', 'D', 'A', 'D', 'D']]],
  'alert.view': [['any', {}, ['D', 'A', 'D', 'A', 'D', 'A']]],
  'alert.ack': [['any', {}, ['D', 'A', 'D', 'A', 'D', 'A']]],
  'alert.run': [['any', {}, ['D', 'D', 'D', 'A', 'D', 'A']]],
  'insider.run': [['any', {}, ['D', 'D', 'D', 'A', 'D', 'A']]],
  'approvalPolicy.view': [['any', {}, ['D', 'D', 'D', 'A', 'D', 'A']]],
  'approvalPolicy.manage': [['any', {}, ['D', 'D', 'D', 'D', 'D', 'A']]],
  'malware.review': [
    ['case member', { isCaseMember: true }, ['D', 'D', 'D', 'A', 'D', 'D']],
    ['own org case, not member', { caseInActorOrg: true }, ['D', 'D', 'D', 'D', 'D', 'D']],
    ['other org, not member', {}, ['D', 'D', 'D', 'D', 'D', 'D']],
  ],
  'insider.review': [
    ['another user', { subjectUserId: OTHER }, ['D', 'D', 'D', 'A', 'D', 'D']],
    ['self', { subjectUserId: ME }, ['D', 'D', 'D', 'D', 'D', 'D']],
    ['unknown subject', {}, ['D', 'D', 'D', 'D', 'D', 'D']],
  ],
  'audit.view': [
    ['own', { auditScope: 'own' }, ['A', 'D', 'D', 'D', 'D', 'D']],
    ['case, member', { auditScope: 'case', isCaseMember: true }, ['D', 'A', 'A', 'A', 'D', 'D']],
    ['org', { auditScope: 'org' }, ['D', 'D', 'D', 'A', 'D', 'D']],
    ['system', { auditScope: 'system' }, ['D', 'D', 'D', 'D', 'D', 'A']],
  ],
};

const actor = (role: Role, over: Partial<Actor> = {}): Actor => ({
  userId: ME,
  org: role === 'FORENSIC_ANALYST' ? 'FSL' : role === 'LEGAL_REVIEWER' ? 'COURT' : 'POLICE',
  roles: [role],
  status: 'ACTIVE',
  mfa: true,
  ...over,
});

const outcome = (allowFlag: boolean, requires?: string): Out =>
  allowFlag ? 'A' : requires === 'APPROVAL' ? 'R' : 'D';

describe('policy matrix (spec §11.3)', () => {
  it('covers every action', () => {
    expect(Object.keys(MATRIX).sort()).toEqual([...ACTIONS].sort());
  });

  for (const action of ACTIONS) {
    for (const [label, ctx, expected] of MATRIX[action]) {
      ROLES.forEach((role, i) => {
        it(`${action} · ${label} · ${role} → ${expected[i]}`, () => {
          const d = can(actor(role), action, ctx);
          expect(outcome(d.allow, d.requires)).toBe(expected[i]);
          if (!d.allow) expect(d.reason).toMatch(/^[A-Z_]+$/);
        });
      });
    }
  }
});

describe('global rules', () => {
  it('denies every action for suspended or revoked accounts, whatever the role', () => {
    for (const status of ['SUSPENDED', 'REVOKED'] as const)
      for (const action of ACTIONS)
        expect(
          can(actor('SUPERVISOR', { status, roles: [...ROLES] }), action, { isCaseMember: true }),
        ).toMatchObject({
          allow: false,
          reason: 'ACCOUNT_INACTIVE',
        });
  });

  it('requires MFA for every action', () => {
    for (const action of ACTIONS)
      expect(
        can(actor('INVESTIGATOR', { mfa: false }), action, { isCaseMember: true }),
      ).toMatchObject({
        allow: false,
        requires: 'MFA_STEP_UP',
      });
  });

  it('system admin never reads evidence content, even with every relation set', () => {
    const godCtx: ResourceCtx = {
      isCaseMember: true,
      sharedWithActor: true,
      isOwnCapture: true,
      approvalGranted: true,
      sensitivity: 'NORMAL',
      reason: 'just looking',
    };
    for (const action of [
      'evidence.viewContent',
      'evidence.download',
      'evidence.viewMeta',
      'case.view',
    ] as const)
      expect(can(actor('SYSTEM_ADMIN'), action, godCtx).allow).toBe(false);
  });

  it('multiple roles: the most permissive outcome wins', () => {
    const both = actor('INVESTIGATOR', { roles: ['INVESTIGATOR', 'SUPERVISOR'] });
    expect(can(both, 'custody.initiateTransfer', { isCaseMember: true, toOrg: 'FSL' }).allow).toBe(
      true,
    );
    const viewer = actor('FIELD_OFFICER', { roles: ['FIELD_OFFICER', 'INVESTIGATOR'] });
    expect(
      can(viewer, 'evidence.viewContent', { sensitivity: 'SEALED', isCaseMember: true }).requires,
    ).toBe('APPROVAL');
  });

  it('a supervisor can never approve their own request, even holding other roles', () => {
    const d = can(actor('SUPERVISOR', { roles: [...ROLES] }), 'approval.decide', {
      requesterId: ME,
    });
    expect(d).toMatchObject({ allow: false, reason: 'SELF_APPROVAL_FORBIDDEN' });
  });
});
