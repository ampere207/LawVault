import { Global, Module } from '@nestjs/common';
import { APP_GUARD } from '@nestjs/core';
import { IdempotencyService } from '../../common/idempotency';
import { AuditController } from '../audit/audit.controller';
import { AuditBatchService } from '../audit/audit-batch.service';
import { AuditService } from '../audit/audit.service';
import { UsersController } from '../users/users.controller';
import { UsersService } from '../users/users.service';
import { AuthController } from './auth.controller';
import { AuthGuard } from './auth.guard';
import { AuthService } from './auth.service';
import { KeysService } from './keys.service';
import { TokensService } from './tokens.service';

@Global()
@Module({
  controllers: [AuthController, UsersController, AuditController],
  providers: [
    KeysService,
    TokensService,
    AuthService,
    AuditService,
    AuditBatchService,
    UsersService,
    IdempotencyService,
    { provide: APP_GUARD, useClass: AuthGuard },
  ],
  exports: [TokensService, AuditService, IdempotencyService],
})
export class AuthModule {}
