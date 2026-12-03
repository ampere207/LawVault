import { SetMetadata, createParamDecorator, type ExecutionContext } from '@nestjs/common';
import type { FastifyRequest } from 'fastify';
import type { Action, Actor } from '../../policy/policy';

export const IS_PUBLIC = 'lv:public';
/** Route needs no bearer token (login, MFA, refresh, health, public verify). */
export const Public = () => SetMetadata(IS_PUBLIC, true);

export const CAN = 'lv:can';
export interface CanMeta {
  action: Action;
  /** Coarse check with no resource relations (role-level), e.g. users.manage. */
  scope?: 'role-only';
  resourceType?: string;
}
/** Coarse, role-level policy check in the guard. Fine-grained checks happen in services with the loaded resource. */
export const Can = (action: Action, resourceType?: string) =>
  SetMetadata(CAN, { action, scope: 'role-only', resourceType } satisfies CanMeta);

export type AuthedRequest = FastifyRequest & { actor?: Actor };

export const CurrentActor = createParamDecorator((_d: unknown, ctx: ExecutionContext): Actor => {
  const req = ctx.switchToHttp().getRequest<AuthedRequest>();
  if (!req.actor) throw new Error('CurrentActor used on a public route');
  return req.actor;
});
