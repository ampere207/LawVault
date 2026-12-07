import {
  type TaskKind,
  getGetCaseMapQueryKey,
  getListCaseTasksQueryKey,
  useCreateTask,
  useGetCaseMap,
  useListCaseTasks,
  useListCaseMembers,
  type CaseMap,
  type MapPoint,
} from '@lawvault/api-client-ts';
import { useQueryClient } from '@tanstack/react-query';
import { Link } from '@tanstack/react-router';
import { MapPin, Pause, Play, TriangleAlert } from 'lucide-react';
import { lazy, Suspense, useEffect, useMemo, useState } from 'react';
import { EmptyState } from '@/components/ds/EmptyState';
import { Button } from '@/components/ui/button';
import { Input, Label } from '@/components/ui/input';
import { errorMessage } from '@/features/auth/errors';
import { TASK_KIND } from '@/features/cases/labels';
import { Loading, ProblemState } from '@/features/cases/states';
import { formatInstant } from '@/lib/format';

const CaseMapView = lazy(() => import('./CaseMapView'));

const SOURCES: Array<[MapPoint['locationSource'], string]> = [
  ['GPS', 'GPS (solid)'],
  ['NETWORK', 'Network (hollow)'],
  ['EXIF', 'EXIF (dotted)'],
  ['MANUAL', 'Manual (dashed)'],
];

/** Capture time when claimed, else when the server received it. */
const when = (p: MapPoint) => Date.parse(p.capturedAt ?? p.receivedAt);

export function MapPanel({ caseId }: { caseId: string }) {
  const map = useGetCaseMap(caseId);
  if (map.isPending)
    return (
      <section className="raised rounded-card border border-line-subtle p-4">
        <Loading label="Loading map" rows={3} />
      </section>
    );
  if (map.isError)
    return (
      <section className="raised rounded-card border border-line-subtle">
        <ProblemState error={map.error} what="the case map" onRetry={() => void map.refetch()} />
      </section>
    );
  return <MapBody caseId={caseId} data={map.data} />;
}

function MapBody({ caseId, data }: { caseId: string; data: CaseMap }) {
  const canManage = useListCaseTasks(caseId).data?.canManage ?? false;
  const [sources, setSources] = useState(() => new Set(SOURCES.map(([s]) => s)));
  const [showTasks, setShowTasks] = useState(true);
  const [selected, setSelected] = useState<string | null>(null);
  const [dropping, setDropping] = useState(false);
  const [draft, setDraft] = useState<{ lat: number; lon: number } | null>(null);
  const [radiusM, setRadiusM] = useState(100);

  const times = useMemo(() => data.points.map(when).sort((a, b) => a - b), [data.points]);
  const [t0, t1] = [times[0] ?? 0, times.at(-1) ?? 0];
  // null = show everything up to the latest capture (follows new data).
  const [cursor, setUntil] = useState<number | null>(null);
  const until = cursor ?? t1;
  const [playing, setPlaying] = useState(false);
  useEffect(() => {
    if (!playing) return;
    const step = Math.max(1, (t1 - t0) / 40);
    const id = setInterval(
      () =>
        setUntil((u) => {
          const next = (u ?? t1) + step;
          if (next >= t1) {
            setPlaying(false);
            return null;
          }
          return next;
        }),
      250,
    );
    return () => clearInterval(id);
  }, [playing, t0, t1]);

  const visible = data.points.filter((p) => sources.has(p.locationSource) && when(p) <= until);
  const conflicted = useMemo(
    () => new Set(data.conflicts.flatMap((c) => c.evidenceIds)),
    [data.conflicts],
  );
  const sel = data.points.find((p) => p.evidenceId === selected);
  const nothing = data.points.length === 0 && data.tasks.length === 0;

  return (
    <div className="grid gap-4 xl:grid-cols-[1fr_20rem]">
      <section
        aria-label="Case map"
        className="raised flex flex-col gap-3 rounded-card border border-line-subtle p-4"
      >
        <div className="flex flex-wrap items-center gap-x-4 gap-y-2 text-body-s">
          {SOURCES.map(([s, label]) => (
            <label key={s} htmlFor={`src-${s}`} className="inline-flex items-center gap-1.5">
              <input
                id={`src-${s}`}
                type="checkbox"
                checked={sources.has(s)}
                onChange={(e) => {
                  const next = new Set(sources);
                  if (e.target.checked) next.add(s);
                  else next.delete(s);
                  setSources(next);
                }}
              />
              {label}
            </label>
          ))}
          <label htmlFor="src-tasks" className="inline-flex items-center gap-1.5">
            <input
              id="src-tasks"
              type="checkbox"
              checked={showTasks}
              onChange={(e) => setShowTasks(e.target.checked)}
            />
            Tasks
          </label>
          {canManage && (
            <Button
              size="sm"
              variant={dropping ? 'primary' : 'secondary'}
              className="ml-auto"
              onClick={() => {
                setDropping(!dropping);
                setDraft(null);
              }}
            >
              <MapPin aria-hidden /> {dropping ? 'Click the map to place it' : 'Drop a task'}
            </Button>
          )}
        </div>
        {nothing ? (
          <EmptyState
            title="Nothing to place yet"
            body="Evidence with a recorded location and tasks appear here. Items without a location are listed beside the map."
          />
        ) : null}
        <Suspense fallback={<Loading label="Loading map" rows={4} />}>
          <CaseMapView
            points={visible}
            tasks={showTasks ? data.tasks : []}
            conflicted={conflicted}
            selected={selected}
            draft={draft ? { ...draft, radiusM } : null}
            onSelect={setSelected}
            {...(dropping ? { onPick: (lat: number, lon: number) => setDraft({ lat, lon }) } : {})}
          />
        </Suspense>
        {times.length > 1 && (
          <div className="flex items-center gap-3">
            <Button
              size="sm"
              variant="ghost"
              aria-label={playing ? 'Pause playback' : 'Play captures over time'}
              onClick={() => {
                if (!playing && until >= t1) setUntil(t0);
                setPlaying(!playing);
              }}
            >
              {playing ? <Pause aria-hidden /> : <Play aria-hidden />}
            </Button>
            <input
              type="range"
              aria-label="Show captures up to"
              className="flex-1 accent-brand-brass"
              min={t0}
              max={t1}
              value={until}
              onChange={(e) => {
                setPlaying(false);
                setUntil(Number(e.target.value));
              }}
            />
            <span className="w-44 text-right font-mono text-caption text-text-secondary tabular">
              ≤ {formatInstant(new Date(until).toISOString())}
            </span>
          </div>
        )}
        <p className="text-caption text-text-secondary">
          Positions are what the device or person claimed, drawn with their accuracy circle. Time is
          capture time where claimed, otherwise server receipt. OpenStreetMap tiles.
        </p>
        {draft && (
          <TaskDraft
            caseId={caseId}
            at={draft}
            radiusM={radiusM}
            setRadiusM={setRadiusM}
            onDone={() => {
              setDraft(null);
              setDropping(false);
            }}
          />
        )}
      </section>
      <aside className="flex flex-col gap-4">
        {sel && (
          <section className="raised rounded-card border border-line-subtle p-4 text-body-s">
            <Link
              to="/evidence/$evidenceId"
              params={{ evidenceId: sel.evidenceId }}
              className="font-semibold hover:underline"
            >
              <span className="font-mono">{sel.code}</span> · {sel.title}
            </Link>
            <dl className="mt-2 grid grid-cols-[auto_1fr] gap-x-3 gap-y-1">
              <dt className="text-text-secondary">Place</dt>
              <dd className="font-mono tabular">
                {sel.lat.toFixed(5)}, {sel.lon.toFixed(5)}
              </dd>
              <dt className="text-text-secondary">Source</dt>
              <dd>
                {sel.locationSource}
                {sel.accuracyM ? ` ±${Math.round(sel.accuracyM)} m` : ' · accuracy unknown'}
              </dd>
              <dt className="text-text-secondary">Captured</dt>
              <dd>
                {sel.capturedAt
                  ? `${formatInstant(sel.capturedAt)} (${sel.capturedAtSource ?? 'source unknown'})`
                  : '— missing'}
              </dd>
              <dt className="text-text-secondary">Collector</dt>
              <dd>{sel.collector?.name ?? '— unknown'}</dd>
            </dl>
          </section>
        )}
        <section
          aria-label="Location conflicts"
          className="raised rounded-card border border-line-subtle p-4"
        >
          <h3 className="mb-2 font-semibold">Flagged for review ({data.conflicts.length})</h3>
          {data.conflicts.length === 0 ? (
            <p className="text-body-s text-text-secondary">No location or time conflicts found.</p>
          ) : (
            <ul className="flex flex-col gap-2 text-body-s">
              {data.conflicts.map((c, i) => (
                <li key={i} className="flex gap-2">
                  <TriangleAlert
                    aria-hidden
                    className="mt-0.5 size-4 shrink-0 text-state-pending"
                  />
                  <button
                    type="button"
                    className="text-left hover:underline"
                    onClick={() => setSelected(c.evidenceIds[0] ?? null)}
                  >
                    {c.summary}
                  </button>
                </li>
              ))}
            </ul>
          )}
          <p className="mt-2 text-caption text-text-secondary">
            A flag asks a person to check; positions are never corrected automatically.
          </p>
        </section>
        <section
          aria-label="No location"
          className="rounded-card border border-line-subtle p-4 hatched"
        >
          <h3 className="mb-2 font-semibold">No location ({data.noLocation.length})</h3>
          {data.noLocation.length === 0 ? (
            <p className="text-body-s text-text-secondary">Every item has a recorded location.</p>
          ) : (
            <ul className="flex max-h-64 flex-col gap-1 overflow-auto text-body-s">
              {data.noLocation.map((n) => (
                <li key={n.evidenceId}>
                  <Link
                    to="/evidence/$evidenceId"
                    params={{ evidenceId: n.evidenceId }}
                    className="hover:underline"
                  >
                    <span className="font-mono">{n.code}</span> · {n.title}
                  </Link>
                </li>
              ))}
            </ul>
          )}
        </section>
      </aside>
    </div>
  );
}

function TaskDraft(p: {
  caseId: string;
  at: { lat: number; lon: number };
  radiusM: number;
  setRadiusM: (r: number) => void;
  onDone: () => void;
}) {
  const qc = useQueryClient();
  const members = useListCaseMembers(p.caseId);
  const [key, setKey] = useState(() => crypto.randomUUID());
  const create = useCreateTask({ request: { headers: { 'Idempotency-Key': key } } });
  const [title, setTitle] = useState('');
  const [kind, setKind] = useState<TaskKind>('GENERAL');
  const [instructions, setInstructions] = useState('');
  const [assigneeId, setAssigneeId] = useState('');
  const [due, setDue] = useState('');
  const [error, setError] = useState<string | null>(null);

  const submit = async () => {
    setError(null);
    try {
      await create.mutateAsync({
        id: p.caseId,
        data: {
          title: title.trim(),
          kind,
          lat: p.at.lat,
          lon: p.at.lon,
          radiusM: p.radiusM,
          ...(instructions.trim() ? { instructions: instructions.trim() } : {}),
          ...(assigneeId ? { assigneeId } : {}),
          ...(due ? { dueAt: new Date(due).toISOString() } : {}),
        },
      });
      setKey(crypto.randomUUID());
      await Promise.all([
        qc.invalidateQueries({ queryKey: getGetCaseMapQueryKey(p.caseId) }),
        qc.invalidateQueries({ queryKey: getListCaseTasksQueryKey(p.caseId) }),
      ]);
      p.onDone();
    } catch (e) {
      setError(errorMessage(e));
    }
  };

  return (
    <form
      aria-label="New task"
      className="grid gap-3 rounded-card border border-line-strong p-3 md:grid-cols-2"
      onSubmit={(e) => {
        e.preventDefault();
        void submit();
      }}
    >
      <p className="font-mono text-caption text-text-secondary md:col-span-2">
        New task at {p.at.lat.toFixed(5)}, {p.at.lon.toFixed(5)}
      </p>
      <div className="flex flex-col gap-1.5">
        <Label htmlFor="task-title">Title</Label>
        <Input id="task-title" value={title} onChange={(e) => setTitle(e.target.value)} />
      </div>
      <div className="flex flex-col gap-1.5">
        <Label htmlFor="task-radius">Radius (m)</Label>
        <Input
          id="task-radius"
          type="number"
          min={5}
          max={50000}
          value={p.radiusM}
          onChange={(e) => p.setRadiusM(Number(e.target.value) || 100)}
        />
      </div>
      <div className="flex flex-col gap-1.5">
        <Label htmlFor="task-kind">Kind</Label>
        <select
          id="task-kind"
          value={kind}
          onChange={(e) => setKind(e.target.value as TaskKind)}
          aria-describedby="task-kind-hint"
          className="h-11 rounded-input border border-line-strong bg-bg-sunken px-3 text-body"
        >
          {(Object.keys(TASK_KIND) as TaskKind[]).map((k) => (
            <option key={k} value={k}>
              {TASK_KIND[k]}
            </option>
          ))}
        </select>
        <p id="task-kind-hint" className="text-caption text-text-secondary">
          Search/seizure and scene-visit tasks are checked for a linked video recording.
        </p>
      </div>
      <div className="flex flex-col gap-1.5">
        <Label htmlFor="task-assignee">Assign to</Label>
        <select
          id="task-assignee"
          value={assigneeId}
          onChange={(e) => setAssigneeId(e.target.value)}
          className="h-11 rounded-input border border-line-strong bg-bg-sunken px-3 text-body"
        >
          <option value="">Unassigned</option>
          {(members.data?.items ?? []).map((m) => (
            <option key={m.user.id} value={m.user.id}>
              {m.user.name}
            </option>
          ))}
        </select>
      </div>
      <div className="flex flex-col gap-1.5">
        <Label htmlFor="task-due">Due</Label>
        <Input
          id="task-due"
          type="datetime-local"
          value={due}
          onChange={(e) => setDue(e.target.value)}
        />
      </div>
      <div className="flex flex-col gap-1.5 md:col-span-2">
        <Label htmlFor="task-instructions">Instructions</Label>
        <textarea
          id="task-instructions"
          rows={2}
          className="w-full rounded-input border border-line-strong bg-bg-sunken px-3 py-2 text-body"
          value={instructions}
          onChange={(e) => setInstructions(e.target.value)}
        />
      </div>
      {error && (
        <p role="alert" className="text-body-s text-state-mismatch md:col-span-2">
          {error}
        </p>
      )}
      <div className="flex gap-2 md:col-span-2">
        <Button type="submit" disabled={create.isPending || title.trim().length < 3}>
          {create.isPending ? 'Saving…' : 'Create task'}
        </Button>
        <Button type="button" variant="ghost" onClick={p.onDone}>
          Cancel
        </Button>
      </div>
    </form>
  );
}
