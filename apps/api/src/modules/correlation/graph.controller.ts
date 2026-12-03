import { Controller, Get, Injectable, Param, Req } from '@nestjs/common';
import type { FastifyRequest } from 'fastify';
import { config } from '../../common/config';
import { Problem } from '../../common/problem';
import { parse } from '../../common/validate';
import { CaseGraphSchema, graphRoutes } from '../../contracts/graph';
import type { Actor } from '../../policy/policy';
import { AuditService } from '../audit/audit.service';
import { CurrentActor } from '../auth/decorators';
import { reqMeta } from '../auth/request-meta';
import { actorFields, CaseAccess, type Meta } from '../cases/case-access.service';

/**
 * Graph reads are proxied (spec §6.2): Neo4j is written and read only by the AI service; the API authorizes, audits
 * and validates the response against the contract.
 */
@Injectable()
export class GraphService {
  constructor(
    private readonly access: CaseAccess,
    private readonly audit: AuditService,
  ) {}

  async get(actor: Actor, caseId: string, meta: Meta) {
    const { ctx } = await this.access.load(actor, caseId);
    const target = { resourceType: 'Case', resourceId: caseId, caseId };
    // The graph shows correlation suggestions and extracted entities: same rule as the review queue.
    await this.access.enforce(actor, 'correlation.review', ctx, target, meta);
    const { AI_SERVICE_URL: url, AI_SERVICE_TOKEN: token } = config();
    if (!url || !token)
      throw new Problem(503, 'GRAPH_UNAVAILABLE', 'The evidence graph is not configured');
    let res: Response;
    try {
      res = await fetch(`${url}/graph/cases/${caseId}`, {
        headers: { 'x-lv-service-token': token },
        signal: AbortSignal.timeout(15_000),
      });
    } catch {
      throw new Problem(503, 'GRAPH_UNAVAILABLE', 'The AI service is not reachable');
    }
    if (!res.ok) throw new Problem(503, 'GRAPH_UNAVAILABLE', `AI service answered ${res.status}`);
    const graph = CaseGraphSchema.parse(await res.json());
    await this.audit.record({
      ...actorFields(actor),
      action: 'graph.view',
      ...target,
      result: 'ALLOW',
      ...meta,
    });
    return graph;
  }
}

@Controller()
export class GraphController {
  constructor(private readonly graph: GraphService) {}

  @Get('cases/:id/graph')
  get(@Param() params: unknown, @CurrentActor() actor: Actor, @Req() req: FastifyRequest) {
    const { id } = parse(graphRoutes.get.params, params);
    return this.graph.get(actor, id, reqMeta(req));
  }
}
