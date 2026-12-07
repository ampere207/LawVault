/**
 * Location/time plausibility (spec §18 conflict flags). Pure: the same device (or collector) reported at two places
 * too far apart for the time between the claims. Accuracy radii and time uncertainty are given to the claims, so
 * only clear cases are flagged. A flag asks for review; nothing is ever corrected automatically.
 */

export interface TimedPoint {
  evidenceId: string;
  /** Device id, else the collector's user id. */
  source: string;
  lat: number;
  lon: number;
  accuracyM: number | null;
  at: Date;
  uncertaintySec: number | null;
}

export interface TravelConflict {
  evidenceIds: [string, string];
  distanceM: number;
  seconds: number;
  speedKmh: number;
}

/** Engineering threshold (not from the spec): faster than road travel plus a margin. */
export const MAX_SPEED_MS = 70; // ≈ 250 km/h
/** Below this net distance, GPS drift explains the gap. */
export const MIN_DISTANCE_M = 1000;

const R = 6_371_000;
export function haversineM(aLat: number, aLon: number, bLat: number, bLon: number): number {
  const rad = (d: number) => (d * Math.PI) / 180;
  const dLat = rad(bLat - aLat);
  const dLon = rad(bLon - aLon);
  const h =
    Math.sin(dLat / 2) ** 2 + Math.cos(rad(aLat)) * Math.cos(rad(bLat)) * Math.sin(dLon / 2) ** 2;
  return 2 * R * Math.asin(Math.min(1, Math.sqrt(h)));
}

export function travelConflicts(points: readonly TimedPoint[]): TravelConflict[] {
  const bySource = new Map<string, TimedPoint[]>();
  for (const p of points) bySource.set(p.source, [...(bySource.get(p.source) ?? []), p]);
  const out: TravelConflict[] = [];
  for (const list of bySource.values()) {
    const sorted = [...list].sort((a, b) => a.at.getTime() - b.at.getTime());
    for (const [i, b] of sorted.entries()) {
      const a = sorted[i - 1];
      if (!a) continue;
      const distanceM = haversineM(a.lat, a.lon, b.lat, b.lon);
      const net = distanceM - (a.accuracyM ?? 0) - (b.accuracyM ?? 0);
      if (net <= MIN_DISTANCE_M) continue;
      const seconds =
        Math.abs(b.at.getTime() - a.at.getTime()) / 1000 +
        (a.uncertaintySec ?? 0) +
        (b.uncertaintySec ?? 0);
      if (net / Math.max(seconds, 1) <= MAX_SPEED_MS) continue;
      out.push({
        evidenceIds: [a.evidenceId, b.evidenceId],
        distanceM: Math.round(distanceM),
        seconds: Math.round(seconds),
        speedKmh: Math.round((net / Math.max(seconds, 1)) * 3.6),
      });
    }
  }
  return out;
}
