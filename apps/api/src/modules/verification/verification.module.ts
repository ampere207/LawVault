import { Module } from '@nestjs/common';
import { EvidenceModule } from '../evidence/evidence.module';
import { QrService } from './qr.service';
import { VerificationController } from './verification.controller';
import { VerificationService } from './verification.service';

/** Signed QR tokens and the public, login-free verification endpoints (P1.5). */
@Module({
  imports: [EvidenceModule],
  controllers: [VerificationController],
  providers: [QrService, VerificationService],
  exports: [QrService],
})
export class VerificationModule {}
