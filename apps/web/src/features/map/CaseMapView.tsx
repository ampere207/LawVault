// Leaflet map (spec §18). Loaded lazily so Leaflet never reaches the rest of the bundle or the unit tests.
import type { MapPoint, Task } from '@lawvault/api-client-ts';
import 'leaflet/dist/leaflet.css';
import { latLngBounds } from 'leaflet';
import { useEffect } from 'react';
import {
  Circle,
  CircleMarker,
  MapContainer,
  TileLayer,
  Tooltip,
  useMap,
  useMapEvents,
} from 'react-leaflet';

const TILE_URL =
  (import.meta.env.VITE_MAP_TILE_URL as string | undefined) ??
  'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
const TILE_ATTRIBUTION =
  (import.meta.env.VITE_MAP_TILE_ATTRIBUTION as string | undefined) ??
  '&copy; OpenStreetMap contributors';

/** Marker style by location source (spec §18): GPS solid, network hollow, EXIF dotted, manual dashed. */
const SOURCE_CLASS: Record<MapPoint['locationSource'], string> = {
  GPS: 'lv-pt lv-pt-gps',
  NETWORK: 'lv-pt lv-pt-network',
  EXIF: 'lv-pt lv-pt-exif',
  MANUAL: 'lv-pt lv-pt-manual',
  NONE: 'lv-pt',
};

const SOURCE_DASH: Partial<Record<MapPoint['locationSource'], string>> = {
  EXIF: '1 4',
  MANUAL: '5 3',
};

export interface CaseMapViewProps {
  points: MapPoint[];
  tasks: Task[];
  conflicted: Set<string>;
  selected: string | null;
  draft: { lat: number; lon: number; radiusM: number } | null;
  onSelect: (evidenceId: string) => void;
  onPick?: (lat: number, lon: number) => void;
}

export default function CaseMapView(p: CaseMapViewProps) {
  return (
    <MapContainer
      center={[12.2958, 76.6394]}
      zoom={12}
      className={`h-[32rem] w-full rounded-card ${p.onPick ? 'cursor-crosshair' : ''}`}
      attributionControl
    >
      <TileLayer url={TILE_URL} attribution={TILE_ATTRIBUTION} />
      <Fit points={p.points} tasks={p.tasks} />
      {p.onPick && <Picker onPick={p.onPick} />}
      {p.tasks.map((t) => (
        <Circle
          key={t.id}
          center={[t.lat, t.lon]}
          radius={t.radiusM}
          pathOptions={{
            className: `lv-task lv-task-${t.overdue ? 'overdue' : t.status.toLowerCase()}`,
          }}
        >
          <Tooltip>
            Task: {t.title} · {t.status.toLowerCase()}
            {t.overdue ? ' (overdue)' : ''}
            {t.assignee ? ` · ${t.assignee.name}` : ' · unassigned'}
          </Tooltip>
        </Circle>
      ))}
      {p.points.map((pt) =>
        pt.accuracyM ? (
          <Circle
            key={`acc-${pt.evidenceId}`}
            center={[pt.lat, pt.lon]}
            radius={pt.accuracyM}
            pathOptions={{ className: 'lv-acc' }}
            interactive={false}
          />
        ) : null,
      )}
      {p.points.map((pt) => {
        const cls = [
          SOURCE_CLASS[pt.locationSource],
          pt.integrity === 'MISMATCH' ? 'lv-pt-mismatch' : '',
          p.conflicted.has(pt.evidenceId) ? 'lv-pt-conflict' : '',
          p.selected === pt.evidenceId ? 'lv-pt-selected' : '',
        ].join(' ');
        return (
          <CircleMarker
            key={pt.evidenceId}
            center={[pt.lat, pt.lon]}
            radius={p.selected === pt.evidenceId ? 10 : 7}
            pathOptions={{
              className: cls,
              ...(SOURCE_DASH[pt.locationSource]
                ? { dashArray: SOURCE_DASH[pt.locationSource] }
                : {}),
            }}
            eventHandlers={{ click: () => p.onSelect(pt.evidenceId) }}
          >
            <Tooltip>
              {pt.code} · {pt.title} · {pt.locationSource}
              {pt.accuracyM ? ` ±${Math.round(pt.accuracyM)} m` : ' · accuracy unknown'}
            </Tooltip>
          </CircleMarker>
        );
      })}
      {p.draft && (
        <Circle
          center={[p.draft.lat, p.draft.lon]}
          radius={p.draft.radiusM}
          pathOptions={{ className: 'lv-task lv-task-draft' }}
        />
      )}
    </MapContainer>
  );
}

function Fit({ points, tasks }: { points: MapPoint[]; tasks: Task[] }) {
  const map = useMap();
  const key = `${points.length}:${tasks.length}`;
  useEffect(() => {
    const ll: Array<[number, number]> = [
      ...points.map((x) => [x.lat, x.lon] as [number, number]),
      ...tasks.map((x) => [x.lat, x.lon] as [number, number]),
    ];
    if (ll.length) map.fitBounds(latLngBounds(ll), { padding: [32, 32], maxZoom: 16 });
    // Refit only when the set changes, not on every playback tick.
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [map, key]);
  return null;
}

function Picker({ onPick }: { onPick: (lat: number, lon: number) => void }) {
  useMapEvents({ click: (e) => onPick(e.latlng.lat, e.latlng.lng) });
  return null;
}
