import type { OrgCode, Role, UserStatus } from '@lawvault/api-client-ts';

export const ROLE_LABEL: Record<Role, string> = {
  FIELD_OFFICER: 'Field officer',
  INVESTIGATOR: 'Investigator',
  FORENSIC_ANALYST: 'Forensic analyst',
  SUPERVISOR: 'Supervisor',
  LEGAL_REVIEWER: 'Legal reviewer',
  SYSTEM_ADMIN: 'System admin',
};

export const ORG_LABEL: Record<OrgCode, string> = { POLICE: 'Police', FSL: 'FSL', COURT: 'Court' };

export const STATUS_LABEL: Record<UserStatus, string> = {
  ACTIVE: 'Active',
  SUSPENDED: 'Suspended',
  REVOKED: 'Revoked',
};
