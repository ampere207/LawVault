import { describe, expect, it } from 'vitest';
import { parseReply } from './scan';

const ENGINE = 'ClamAV 1.4.7/28203/Sun Dec  6 06:28:47 2026';

describe('clamd reply', () => {
  it('reads OK as clean and FOUND as a detection with the signature name', () => {
    expect(parseReply('stream: OK', ENGINE)).toEqual({ result: 'CLEAN', engine: ENGINE });
    expect(parseReply('stream: Win.Test.EICAR_HDB-1 FOUND', ENGINE)).toEqual({
      result: 'DETECTED',
      engine: ENGINE,
      signature: 'Win.Test.EICAR_HDB-1',
    });
  });

  it('never reads an error or a size limit as clean', () => {
    expect(parseReply('INSTREAM size limit exceeded. ERROR', ENGINE)).toMatchObject({
      result: 'NOT_SCANNED',
      reason: 'TOO_LARGE',
    });
    expect(parseReply("stream: Can't allocate memory ERROR", ENGINE)).toMatchObject({
      result: 'NOT_SCANNED',
      reason: 'SCANNER_ERROR',
    });
    expect(parseReply('', ENGINE)).toMatchObject({ result: 'NOT_SCANNED' });
  });
});
