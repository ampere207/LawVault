import { describe, expect, it } from 'vitest';
import { formatInstant, formatUncertainty } from './format';

describe('formatInstant', () => {
  it('renders in Asia/Kolkata by default with IST', () => {
    expect(formatInstant('2026-03-14T08:33:22Z')).toBe('14 Mar 2026, 14:03:22 IST');
  });
  it('compact shows time only', () => {
    expect(formatInstant('2026-03-14T08:33:22Z', { compact: true })).toBe('14:03:22');
  });
  it('flags invalid input instead of guessing', () => {
    expect(formatInstant('not a time')).toBe('invalid time');
  });
});

describe('formatUncertainty', () => {
  it.each([
    [2, '±2 s'],
    [180, '±3 min'],
    [3600, '±1 h'],
  ])('%s s → %s', (s, out) => expect(formatUncertainty(s)).toBe(out));
  it('returns null when unknown', () => {
    expect(formatUncertainty(undefined)).toBeNull();
  });
});
