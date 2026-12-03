import { Injectable, Logger } from '@nestjs/common';
import { config } from '../../common/config';
import { uuidv7 } from '../../infra/ids';
import { PrismaService } from '../../infra/prisma.service';
import { RedisService } from '../../infra/redis.service';

/** The content pipeline set run for every original (spec §13.3); the worker picks steps by media type. */
export const CONTENT_PIPELINE = 'content';

/**
 * Queues content analysis (spec §13.1): an AnalysisJob row, then a message on the Redis stream `lv.jobs`.
 * Off when no AI worker is configured (AI_SERVICE_TOKEN unset). Publishing failures leave the job QUEUED; it can be
 * re-published from the evidence page.
 */
@Injectable()
export class AnalysisQueue {
  private readonly log = new Logger('AnalysisQueue');

  constructor(
    private readonly db: PrismaService,
    private readonly redis: RedisService,
  ) {}

  get enabled() {
    return !!config().AI_SERVICE_TOKEN;
  }

  async enqueue(
    ev: { id: string; caseId: string },
    requestedById: string | null,
    requestId?: string,
  ) {
    const job = await this.db.analysisJob.create({
      data: {
        id: uuidv7(),
        evidenceId: ev.id,
        caseId: ev.caseId,
        pipeline: CONTENT_PIPELINE,
        requestedById,
      },
    });
    await this.publish(job, requestId);
    return job;
  }

  async publish(
    job: {
      id: string;
      pipeline: string;
      evidenceId: string;
      caseId: string;
      requestedById: string | null;
    },
    requestId?: string,
  ) {
    try {
      await this.redis.xadd(
        config().AI_JOBS_STREAM,
        'MAXLEN',
        '~',
        '10000',
        '*',
        'job',
        JSON.stringify({
          jobId: job.id,
          pipeline: job.pipeline,
          evidenceIds: [job.evidenceId],
          caseId: job.caseId,
          requestedBy: job.requestedById,
          requestId: requestId ?? null,
          params: {},
        }),
      );
    } catch (e) {
      this.log.warn(`could not publish analysis job ${job.id}: ${(e as Error).message}`);
    }
  }
}
