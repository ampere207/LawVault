import { Body, Controller, Get, Param, Patch, Req } from '@nestjs/common';
import type { FastifyRequest } from 'fastify';
import { parse } from '../../common/validate';
import { approvalPolicyRoutes } from '../../contracts';
import type { Actor } from '../../policy/policy';
import { Can, CurrentActor } from '../auth/decorators';
import { reqMeta } from '../auth/request-meta';
import { ApprovalPoliciesService } from './approval-policies.service';

@Controller('approval-policies')
export class ApprovalPoliciesController {
  constructor(private readonly policies: ApprovalPoliciesService) {}

  @Get()
  @Can('approvalPolicy.view', 'ApprovalPolicy')
  list() {
    return this.policies.list();
  }

  @Patch(':kind')
  @Can('approvalPolicy.manage', 'ApprovalPolicy')
  update(
    @Param() params: unknown,
    @Body() body: unknown,
    @CurrentActor() actor: Actor,
    @Req() req: FastifyRequest,
  ) {
    const { kind } = parse(approvalPolicyRoutes.update.params, params);
    return this.policies.update(
      actor,
      kind,
      parse(approvalPolicyRoutes.update.body, body ?? {}),
      reqMeta(req),
    );
  }
}
