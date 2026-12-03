import { Module } from '@nestjs/common';
import { APP_FILTER } from '@nestjs/core';
import { LoggerModule } from 'nestjs-pino';
import { loggerParams } from './common/logger';
import { ProblemFilter } from './common/problem.filter';
import { HealthModule } from './modules/health/health.module';

@Module({
  imports: [LoggerModule.forRoot(loggerParams), HealthModule],
  providers: [{ provide: APP_FILTER, useClass: ProblemFilter }],
})
export class AppModule {}
