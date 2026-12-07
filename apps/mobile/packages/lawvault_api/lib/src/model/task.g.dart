// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'task.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$TaskCWProxy {
  Task id(String id);

  Task caseId(String caseId);

  Task caseCode(String caseCode);

  Task title(String title);

  Task kind(TaskKind kind);

  Task instructions(String? instructions);

  Task lat(num lat);

  Task lon(num lon);

  Task radiusM(int radiusM);

  Task assignee(PersonRef? assignee);

  Task dueAt(DateTime? dueAt);

  Task overdue(bool overdue);

  Task status(TaskStatus status);

  Task evidence(List<ApprovalEvidence> evidence);

  Task completionNote(String? completionNote);

  Task completedAt(DateTime? completedAt);

  Task completedBy(PersonRef? completedBy);

  Task createdBy(PersonRef? createdBy);

  Task createdAt(DateTime createdAt);

  Task updatedAt(DateTime updatedAt);

  Task can(TaskCan can);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Task(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Task(...).copyWith(id: 12, name: "My name")
  /// ````
  Task call({
    String id,
    String caseId,
    String caseCode,
    String title,
    TaskKind kind,
    String? instructions,
    num lat,
    num lon,
    int radiusM,
    PersonRef? assignee,
    DateTime? dueAt,
    bool overdue,
    TaskStatus status,
    List<ApprovalEvidence> evidence,
    String? completionNote,
    DateTime? completedAt,
    PersonRef? completedBy,
    PersonRef? createdBy,
    DateTime createdAt,
    DateTime updatedAt,
    TaskCan can,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfTask.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfTask.copyWith.fieldName(...)`
class _$TaskCWProxyImpl implements _$TaskCWProxy {
  const _$TaskCWProxyImpl(this._value);

  final Task _value;

  @override
  Task id(String id) => this(id: id);

  @override
  Task caseId(String caseId) => this(caseId: caseId);

  @override
  Task caseCode(String caseCode) => this(caseCode: caseCode);

  @override
  Task title(String title) => this(title: title);

  @override
  Task kind(TaskKind kind) => this(kind: kind);

  @override
  Task instructions(String? instructions) => this(instructions: instructions);

  @override
  Task lat(num lat) => this(lat: lat);

  @override
  Task lon(num lon) => this(lon: lon);

  @override
  Task radiusM(int radiusM) => this(radiusM: radiusM);

  @override
  Task assignee(PersonRef? assignee) => this(assignee: assignee);

  @override
  Task dueAt(DateTime? dueAt) => this(dueAt: dueAt);

  @override
  Task overdue(bool overdue) => this(overdue: overdue);

  @override
  Task status(TaskStatus status) => this(status: status);

  @override
  Task evidence(List<ApprovalEvidence> evidence) => this(evidence: evidence);

  @override
  Task completionNote(String? completionNote) =>
      this(completionNote: completionNote);

  @override
  Task completedAt(DateTime? completedAt) => this(completedAt: completedAt);

  @override
  Task completedBy(PersonRef? completedBy) => this(completedBy: completedBy);

  @override
  Task createdBy(PersonRef? createdBy) => this(createdBy: createdBy);

  @override
  Task createdAt(DateTime createdAt) => this(createdAt: createdAt);

  @override
  Task updatedAt(DateTime updatedAt) => this(updatedAt: updatedAt);

  @override
  Task can(TaskCan can) => this(can: can);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Task(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Task(...).copyWith(id: 12, name: "My name")
  /// ````
  Task call({
    Object? id = const $CopyWithPlaceholder(),
    Object? caseId = const $CopyWithPlaceholder(),
    Object? caseCode = const $CopyWithPlaceholder(),
    Object? title = const $CopyWithPlaceholder(),
    Object? kind = const $CopyWithPlaceholder(),
    Object? instructions = const $CopyWithPlaceholder(),
    Object? lat = const $CopyWithPlaceholder(),
    Object? lon = const $CopyWithPlaceholder(),
    Object? radiusM = const $CopyWithPlaceholder(),
    Object? assignee = const $CopyWithPlaceholder(),
    Object? dueAt = const $CopyWithPlaceholder(),
    Object? overdue = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? evidence = const $CopyWithPlaceholder(),
    Object? completionNote = const $CopyWithPlaceholder(),
    Object? completedAt = const $CopyWithPlaceholder(),
    Object? completedBy = const $CopyWithPlaceholder(),
    Object? createdBy = const $CopyWithPlaceholder(),
    Object? createdAt = const $CopyWithPlaceholder(),
    Object? updatedAt = const $CopyWithPlaceholder(),
    Object? can = const $CopyWithPlaceholder(),
  }) {
    return Task(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      caseId: caseId == const $CopyWithPlaceholder()
          ? _value.caseId
          // ignore: cast_nullable_to_non_nullable
          : caseId as String,
      caseCode: caseCode == const $CopyWithPlaceholder()
          ? _value.caseCode
          // ignore: cast_nullable_to_non_nullable
          : caseCode as String,
      title: title == const $CopyWithPlaceholder()
          ? _value.title
          // ignore: cast_nullable_to_non_nullable
          : title as String,
      kind: kind == const $CopyWithPlaceholder()
          ? _value.kind
          // ignore: cast_nullable_to_non_nullable
          : kind as TaskKind,
      instructions: instructions == const $CopyWithPlaceholder()
          ? _value.instructions
          // ignore: cast_nullable_to_non_nullable
          : instructions as String?,
      lat: lat == const $CopyWithPlaceholder()
          ? _value.lat
          // ignore: cast_nullable_to_non_nullable
          : lat as num,
      lon: lon == const $CopyWithPlaceholder()
          ? _value.lon
          // ignore: cast_nullable_to_non_nullable
          : lon as num,
      radiusM: radiusM == const $CopyWithPlaceholder()
          ? _value.radiusM
          // ignore: cast_nullable_to_non_nullable
          : radiusM as int,
      assignee: assignee == const $CopyWithPlaceholder()
          ? _value.assignee
          // ignore: cast_nullable_to_non_nullable
          : assignee as PersonRef?,
      dueAt: dueAt == const $CopyWithPlaceholder()
          ? _value.dueAt
          // ignore: cast_nullable_to_non_nullable
          : dueAt as DateTime?,
      overdue: overdue == const $CopyWithPlaceholder()
          ? _value.overdue
          // ignore: cast_nullable_to_non_nullable
          : overdue as bool,
      status: status == const $CopyWithPlaceholder()
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as TaskStatus,
      evidence: evidence == const $CopyWithPlaceholder()
          ? _value.evidence
          // ignore: cast_nullable_to_non_nullable
          : evidence as List<ApprovalEvidence>,
      completionNote: completionNote == const $CopyWithPlaceholder()
          ? _value.completionNote
          // ignore: cast_nullable_to_non_nullable
          : completionNote as String?,
      completedAt: completedAt == const $CopyWithPlaceholder()
          ? _value.completedAt
          // ignore: cast_nullable_to_non_nullable
          : completedAt as DateTime?,
      completedBy: completedBy == const $CopyWithPlaceholder()
          ? _value.completedBy
          // ignore: cast_nullable_to_non_nullable
          : completedBy as PersonRef?,
      createdBy: createdBy == const $CopyWithPlaceholder()
          ? _value.createdBy
          // ignore: cast_nullable_to_non_nullable
          : createdBy as PersonRef?,
      createdAt: createdAt == const $CopyWithPlaceholder()
          ? _value.createdAt
          // ignore: cast_nullable_to_non_nullable
          : createdAt as DateTime,
      updatedAt: updatedAt == const $CopyWithPlaceholder()
          ? _value.updatedAt
          // ignore: cast_nullable_to_non_nullable
          : updatedAt as DateTime,
      can: can == const $CopyWithPlaceholder()
          ? _value.can
          // ignore: cast_nullable_to_non_nullable
          : can as TaskCan,
    );
  }
}

extension $TaskCopyWith on Task {
  /// Returns a callable class that can be used as follows: `instanceOfTask.copyWith(...)` or like so:`instanceOfTask.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$TaskCWProxy get copyWith => _$TaskCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Task _$TaskFromJson(Map<String, dynamic> json) => $checkedCreate('Task', json, (
  $checkedConvert,
) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'caseId',
      'caseCode',
      'title',
      'kind',
      'instructions',
      'lat',
      'lon',
      'radiusM',
      'assignee',
      'dueAt',
      'overdue',
      'status',
      'evidence',
      'completionNote',
      'completedAt',
      'completedBy',
      'createdBy',
      'createdAt',
      'updatedAt',
      'can',
    ],
  );
  final val = Task(
    id: $checkedConvert('id', (v) => v as String),
    caseId: $checkedConvert('caseId', (v) => v as String),
    caseCode: $checkedConvert('caseCode', (v) => v as String),
    title: $checkedConvert('title', (v) => v as String),
    kind: $checkedConvert('kind', (v) => $enumDecode(_$TaskKindEnumMap, v)),
    instructions: $checkedConvert('instructions', (v) => v as String?),
    lat: $checkedConvert('lat', (v) => v as num),
    lon: $checkedConvert('lon', (v) => v as num),
    radiusM: $checkedConvert('radiusM', (v) => (v as num).toInt()),
    assignee: $checkedConvert(
      'assignee',
      (v) => v == null ? null : PersonRef.fromJson(v as Map<String, dynamic>),
    ),
    dueAt: $checkedConvert(
      'dueAt',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    overdue: $checkedConvert('overdue', (v) => v as bool),
    status: $checkedConvert(
      'status',
      (v) => $enumDecode(_$TaskStatusEnumMap, v),
    ),
    evidence: $checkedConvert(
      'evidence',
      (v) => (v as List<dynamic>)
          .map((e) => ApprovalEvidence.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
    completionNote: $checkedConvert('completionNote', (v) => v as String?),
    completedAt: $checkedConvert(
      'completedAt',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    completedBy: $checkedConvert(
      'completedBy',
      (v) => v == null ? null : PersonRef.fromJson(v as Map<String, dynamic>),
    ),
    createdBy: $checkedConvert(
      'createdBy',
      (v) => v == null ? null : PersonRef.fromJson(v as Map<String, dynamic>),
    ),
    createdAt: $checkedConvert('createdAt', (v) => DateTime.parse(v as String)),
    updatedAt: $checkedConvert('updatedAt', (v) => DateTime.parse(v as String)),
    can: $checkedConvert(
      'can',
      (v) => TaskCan.fromJson(v as Map<String, dynamic>),
    ),
  );
  return val;
});

Map<String, dynamic> _$TaskToJson(Task instance) => <String, dynamic>{
  'id': instance.id,
  'caseId': instance.caseId,
  'caseCode': instance.caseCode,
  'title': instance.title,
  'kind': _$TaskKindEnumMap[instance.kind]!,
  'instructions': instance.instructions,
  'lat': instance.lat,
  'lon': instance.lon,
  'radiusM': instance.radiusM,
  'assignee': instance.assignee?.toJson(),
  'dueAt': instance.dueAt?.toIso8601String(),
  'overdue': instance.overdue,
  'status': _$TaskStatusEnumMap[instance.status]!,
  'evidence': instance.evidence.map((e) => e.toJson()).toList(),
  'completionNote': instance.completionNote,
  'completedAt': instance.completedAt?.toIso8601String(),
  'completedBy': instance.completedBy?.toJson(),
  'createdBy': instance.createdBy?.toJson(),
  'createdAt': instance.createdAt.toIso8601String(),
  'updatedAt': instance.updatedAt.toIso8601String(),
  'can': instance.can.toJson(),
};

const _$TaskKindEnumMap = {
  TaskKind.GENERAL: 'GENERAL',
  TaskKind.SEARCH_SEIZURE: 'SEARCH_SEIZURE',
  TaskKind.SCENE_VISIT: 'SCENE_VISIT',
};

const _$TaskStatusEnumMap = {
  TaskStatus.OPEN: 'OPEN',
  TaskStatus.DONE: 'DONE',
  TaskStatus.CANCELLED: 'CANCELLED',
};
