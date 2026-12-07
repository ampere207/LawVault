import { describe, expect, it } from 'vitest';
import { haversineM, travelConflicts, type TimedPoint } from './conflicts';

const at = (min: number) => new Date(Date.UTC(2026, 11, 1, 10, min));
const p = (id: string, lat: number, lon: number, min: number, extra: Partial<TimedPoint> = {}) => ({
  evidenceId: id,
  source: 'dev-1',
  lat,
  lon,
  accuracyM: 10,
  at: at(min),
  uncertaintySec: null,
  ...extra,
});

describe('travelConflicts', () => {
  it('measures distance', () => {
    // Mysuru palace → Mysuru zoo, about 2.1 km.
    expect(haversineM(12.3052, 76.6552, 12.3022, 76.6643)).toBeGreaterThan(900);
  });

  it('flags the same device 40 km apart in 5 minutes', () => {
    const r = travelConflicts([p('a', 12.3, 76.65, 0), p('b', 12.66, 76.65, 5)]);
    expect(r).toEqual([expect.objectContaining({ evidenceIds: ['a', 'b'] })]);
    expect(r[0]?.speedKmh).toBeGreaterThan(400);
  });

  it('accepts plausible travel, GPS drift and different devices', () => {
    expect(travelConflicts([p('a', 12.3, 76.65, 0), p('b', 12.66, 76.65, 60)])).toEqual([]);
    expect(
      travelConflicts([p('a', 12.3, 76.65, 0), p('b', 12.305, 76.65, 1, { accuracyM: 800 })]),
    ).toEqual([]);
    expect(
      travelConflicts([p('a', 12.3, 76.65, 0), p('b', 12.66, 76.65, 5, { source: 'dev-2' })]),
    ).toEqual([]);
  });

  it('gives time uncertainty to the claim', () => {
    expect(
      travelConflicts([p('a', 12.3, 76.65, 0), p('b', 12.66, 76.65, 5, { uncertaintySec: 3600 })]),
    ).toEqual([]);
  });
});
