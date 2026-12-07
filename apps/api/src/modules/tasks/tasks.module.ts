import { Module } from '@nestjs/common';
import { EvidenceModule } from '../evidence/evidence.module';
import { TasksController } from './tasks.controller';
import { TasksService } from './tasks.service';

/** Case map and field tasking (P3.2). */
@Module({
  imports: [EvidenceModule],
  controllers: [TasksController],
  providers: [TasksService],
})
export class TasksModule {}
