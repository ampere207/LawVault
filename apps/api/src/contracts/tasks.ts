// Geospatial map and field tasking (P3.2, spec §18).
import { z } from 'zod';
import { PersonRefSchema } from './cases';
import { IdParams } from './common';
import { IntegrityStateSchema, MediaTypeSchema } from './evidence';
import { route } from './registry';

const AUTHED = ['UNAUTHENTICATED', 'FORBIDDEN', 'MFA_REQUIRED'];

export const LocationSourceSchema = z
  .enum(['GPS', 'NETWORK', 'MANUAL', 'EXIF', 'NONE'])
  .meta({ id: 'LocationSource' });
export const TimeSourceSchema = z
  .enum(['DEVICE', 'SERVER', 'TSA', 'LEDGER', 'EXIF', 'MANUAL', 'EXTERNAL'])
  .meta({ id: 'TimeSource' });
export const TaskStatusSchema = z.enum(['OPEN', 'DONE', 'CANCELLED']).meta({ id: 'TaskStatus' });
export const TaskKindSchema = z
  .enum(['GENERAL', 'SEARCH_SEIZURE', 'SCENE_VISIT'])
  .describe('SEARCH_SEIZURE and SCENE_VISIT tasks are checked by the BNSS recording rules.')
  .meta({ id: 'TaskKind' });

const Lat = z.number().min(-90).max(90);
const Lon = z.number().min(-180).max(180);

export const TaskSchema = z
  .object({
    id: z.uuid(),
    caseId: z.uuid(),
    caseCode: z.string(),
    title: z.string(),
    kind: TaskKindSchema,
    instructions: z.string().nullable(),
    lat: z.number(),
    lon: z.number(),
    radiusM: z.number().int(),
    assignee: PersonRefSchema.nullable(),
    dueAt: z.iso.datetime().nullable(),
    overdue: z.boolean().describe('OPEN and past dueAt (derived on read).'),
    status: TaskStatusSchema,
    evidence: z.array(z.object({ id: z.uuid(), code: z.string(), title: z.string() })),
    completionNote: z.string().nullable(),
    completedAt: z.iso.datetime().nullable(),
    completedBy: PersonRefSchema.nullable(),
    createdBy: PersonRefSchema.nullable(),
    createdAt: z.iso.datetime(),
    updatedAt: z.iso.datetime(),
    can: z.object({ manage: z.boolean(), complete: z.boolean() }),
  })
  .meta({ id: 'Task' });

export const TaskListSchema = z
  .object({ items: z.array(TaskSchema), canManage: z.boolean() })
  .meta({ id: 'TaskList' });

export const CreateTaskRequest = z
  .object({
    title: z.string().trim().min(3).max(200),
    kind: TaskKindSchema.default('GENERAL'),
    instructions: z.string().trim().max(2000).optional(),
    lat: Lat,
    lon: Lon,
    radiusM: z.number().int().min(5).max(50_000).default(100),
    assigneeId: z.uuid().optional().describe('An active member of the case.'),
    dueAt: z.iso.datetime().optional(),
  })
  .meta({ id: 'CreateTaskRequest' });

export const UpdateTaskRequest = z
  .object({
    title: z.string().trim().min(3).max(200).optional(),
    kind: TaskKindSchema.optional(),
    instructions: z.string().trim().max(2000).nullable().optional(),
    lat: Lat.optional(),
    lon: Lon.optional(),
    radiusM: z.number().int().min(5).max(50_000).optional(),
    assigneeId: z.uuid().nullable().optional(),
    dueAt: z.iso.datetime().nullable().optional(),
    status: z
      .enum(['OPEN', 'CANCELLED'])
      .optional()
      .describe('Cancel, or reopen a cancelled task. DONE is set by completing.'),
  })
  .refine((b) => Object.keys(b).length > 0, { message: 'Nothing to change.' })
  .meta({ id: 'UpdateTaskRequest' });

export const CompleteTaskRequest = z
  .object({
    evidenceIds: z
      .array(z.uuid())
      .max(50)
      .optional()
      .describe(
        'Evidence collected for this task (same case). Captures that named the task are added.',
      ),
    note: z.string().trim().max(1000).optional(),
  })
  .meta({ id: 'CompleteTaskRequest' });

export const MapPointSchema = z
  .object({
    evidenceId: z.uuid(),
    code: z.string(),
    title: z.string(),
    mediaType: MediaTypeSchema,
    integrity: IntegrityStateSchema,
    lat: z.number(),
    lon: z.number(),
    accuracyM: z.number().nullable().describe('Claimed accuracy radius; null = unknown.'),
    locationSource: LocationSourceSchema,
    capturedAt: z.iso.datetime().nullable(),
    capturedAtSource: TimeSourceSchema.nullable(),
    receivedAt: z.iso.datetime(),
    collector: PersonRefSchema.nullable(),
    deviceId: z.string().nullable(),
    taskId: z.string().nullable(),
  })
  .meta({ id: 'MapPoint' });

export const MapConflictSchema = z
  .object({
    kind: z.enum(['TRAVEL_SPEED', 'SCREENING_FLAG']),
    evidenceIds: z.array(z.uuid()),
    summary: z
      .string()
      .describe('Flagged for review; positions are never corrected automatically.'),
    distanceM: z.number().nullable(),
    seconds: z.number().nullable(),
    anomalyId: z.uuid().nullable(),
  })
  .meta({ id: 'MapConflict' });

export const CaseMapSchema = z
  .object({
    points: z.array(MapPointSchema),
    noLocation: z
      .array(
        z.object({
          evidenceId: z.uuid(),
          code: z.string(),
          title: z.string(),
          mediaType: MediaTypeSchema,
          receivedAt: z.iso.datetime(),
        }),
      )
      .describe('Items with no recorded location: listed, never placed on the map by guesswork.'),
    tasks: z.array(TaskSchema),
    conflicts: z.array(MapConflictSchema),
  })
  .meta({ id: 'CaseMap' });

const TaskParams = IdParams;

export const taskRoutes = {
  caseMap: route({
    operationId: 'getCaseMap',
    method: 'get',
    path: '/cases/{id}/map',
    summary:
      'Evidence locations with their source and accuracy, tasks, and location/time conflicts.',
    tags: ['tasks'],
    auth: true,
    params: IdParams,
    response: { status: 200, schema: CaseMapSchema },
    errors: [...AUTHED, 'NOT_FOUND'],
  }),
  list: route({
    operationId: 'listCaseTasks',
    method: 'get',
    path: '/cases/{id}/tasks',
    summary: 'Field tasks of a case.',
    tags: ['tasks'],
    auth: true,
    params: IdParams,
    response: { status: 200, schema: TaskListSchema },
    errors: [...AUTHED, 'NOT_FOUND'],
  }),
  create: route({
    operationId: 'createTask',
    method: 'post',
    path: '/cases/{id}/tasks',
    summary:
      'Drop a task (point + radius), optionally assigned with a due time. Requires Idempotency-Key.',
    tags: ['tasks'],
    auth: true,
    params: IdParams,
    body: CreateTaskRequest,
    response: { status: 201, schema: TaskSchema },
    errors: [...AUTHED, 'NOT_FOUND', 'VALIDATION_FAILED', 'IDEMPOTENCY_KEY_REQUIRED', 'CONFLICT'],
  }),
  mine: route({
    operationId: 'listMyTasks',
    method: 'get',
    path: '/tasks/mine',
    summary: 'Tasks assigned to the caller (open first). The phone keeps a copy for offline use.',
    tags: ['tasks'],
    auth: true,
    response: { status: 200, schema: TaskListSchema },
    errors: AUTHED,
  }),
  update: route({
    operationId: 'updateTask',
    method: 'patch',
    path: '/tasks/{id}',
    summary: 'Move, reassign, reschedule, cancel or reopen a task.',
    tags: ['tasks'],
    auth: true,
    params: TaskParams,
    body: UpdateTaskRequest,
    response: { status: 200, schema: TaskSchema },
    errors: [...AUTHED, 'NOT_FOUND', 'VALIDATION_FAILED', 'CONFLICT'],
  }),
  complete: route({
    operationId: 'completeTask',
    method: 'post',
    path: '/tasks/{id}/complete',
    summary:
      'Mark a task done and link the evidence collected. Repeating the same completion is safe (idempotent).',
    tags: ['tasks'],
    auth: true,
    params: TaskParams,
    body: CompleteTaskRequest,
    response: { status: 200, schema: TaskSchema },
    errors: [...AUTHED, 'NOT_FOUND', 'VALIDATION_FAILED', 'CONFLICT'],
  }),
};
