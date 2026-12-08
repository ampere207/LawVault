import { Module } from '@nestjs/common';
import { StorageModule } from '../storage/storage.module';
import { ResilienceController } from './resilience.controller';
import { ResilienceService } from './resilience.service';

/** Evidence availability, integrity and recovery monitor (P3.7, spec §17). */
@Module({
  imports: [StorageModule],
  controllers: [ResilienceController],
  providers: [ResilienceService],
  exports: [ResilienceService],
})
export class ResilienceModule {}
