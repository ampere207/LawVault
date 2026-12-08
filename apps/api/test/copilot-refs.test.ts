import { describe, expect, it } from 'vitest';
import { uuidv7 } from '../src/infra/ids';
import { correlationRef, taskRef } from '../src/modules/copilot/tools.service';

describe('copilot short refs', () => {
  it('differ for items created in the same instant (UUIDv7 heads are timestamps)', () => {
    const ids = Array.from({ length: 50 }, () => uuidv7());
    expect(new Set(ids.map((id) => id.slice(0, 8))).size).toBeLessThan(ids.length);
    expect(new Set(ids.map(taskRef)).size).toBe(ids.length);
    expect(new Set(ids.map(correlationRef)).size).toBe(ids.length);
    expect(taskRef('0193a1b2-0000-7000-8000-00000000ca5e')).toBe('LV-TSK-0000ca5e');
  });
});
