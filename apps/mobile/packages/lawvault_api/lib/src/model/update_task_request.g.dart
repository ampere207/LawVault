// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_task_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$UpdateTaskRequestCWProxy {
  UpdateTaskRequest title(String? title);

  UpdateTaskRequest kind(TaskKind? kind);

  UpdateTaskRequest instructions(String? instructions);

  UpdateTaskRequest lat(num? lat);

  UpdateTaskRequest lon(num? lon);

  UpdateTaskRequest radiusM(int? radiusM);

  UpdateTaskRequest assigneeId(String? assigneeId);

  UpdateTaskRequest dueAt(DateTime? dueAt);

  UpdateTaskRequest status(UpdateTaskRequestStatusEnum? status);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `UpdateTaskRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// UpdateTaskRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  UpdateTaskRequest call({
    String? title,
    TaskKind? kind,
    String? instructions,
    num? lat,
    num? lon,
    int? radiusM,
    String? assigneeId,
    DateTime? dueAt,
    UpdateTaskRequestStatusEnum? status,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfUpdateTaskRequest.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfUpdateTaskRequest.copyWith.fieldName(...)`
class _$UpdateTaskRequestCWProxyImpl implements _$UpdateTaskRequestCWProxy {
  const _$UpdateTaskRequestCWProxyImpl(this._value);

  final UpdateTaskRequest _value;

  @override
  UpdateTaskRequest title(String? title) => this(title: title);

  @override
  UpdateTaskRequest kind(TaskKind? kind) => this(kind: kind);

  @override
  UpdateTaskRequest instructions(String? instructions) =>
      this(instructions: instructions);

  @override
  UpdateTaskRequest lat(num? lat) => this(lat: lat);

  @override
  UpdateTaskRequest lon(num? lon) => this(lon: lon);

  @override
  UpdateTaskRequest radiusM(int? radiusM) => this(radiusM: radiusM);

  @override
  UpdateTaskRequest assigneeId(String? assigneeId) =>
      this(assigneeId: assigneeId);

  @override
  UpdateTaskRequest dueAt(DateTime? dueAt) => this(dueAt: dueAt);

  @override
  UpdateTaskRequest status(UpdateTaskRequestStatusEnum? status) =>
      this(status: status);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `UpdateTaskRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// UpdateTaskRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  UpdateTaskRequest call({
    Object? title = const $CopyWithPlaceholder(),
    Object? kind = const $CopyWithPlaceholder(),
    Object? instructions = const $CopyWithPlaceholder(),
    Object? lat = const $CopyWithPlaceholder(),
    Object? lon = const $CopyWithPlaceholder(),
    Object? radiusM = const $CopyWithPlaceholder(),
    Object? assigneeId = const $CopyWithPlaceholder(),
    Object? dueAt = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
  }) {
    return UpdateTaskRequest(
      title: title == const $CopyWithPlaceholder()
          ? _value.title
          // ignore: cast_nullable_to_non_nullable
          : title as String?,
      kind: kind == const $CopyWithPlaceholder()
          ? _value.kind
          // ignore: cast_nullable_to_non_nullable
          : kind as TaskKind?,
      instructions: instructions == const $CopyWithPlaceholder()
          ? _value.instructions
          // ignore: cast_nullable_to_non_nullable
          : instructions as String?,
      lat: lat == const $CopyWithPlaceholder()
          ? _value.lat
          // ignore: cast_nullable_to_non_nullable
          : lat as num?,
      lon: lon == const $CopyWithPlaceholder()
          ? _value.lon
          // ignore: cast_nullable_to_non_nullable
          : lon as num?,
      radiusM: radiusM == const $CopyWithPlaceholder()
          ? _value.radiusM
          // ignore: cast_nullable_to_non_nullable
          : radiusM as int?,
      assigneeId: assigneeId == const $CopyWithPlaceholder()
          ? _value.assigneeId
          // ignore: cast_nullable_to_non_nullable
          : assigneeId as String?,
      dueAt: dueAt == const $CopyWithPlaceholder()
          ? _value.dueAt
          // ignore: cast_nullable_to_non_nullable
          : dueAt as DateTime?,
      status: status == const $CopyWithPlaceholder()
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as UpdateTaskRequestStatusEnum?,
    );
  }
}

extension $UpdateTaskRequestCopyWith on UpdateTaskRequest {
  /// Returns a callable class that can be used as follows: `instanceOfUpdateTaskRequest.copyWith(...)` or like so:`instanceOfUpdateTaskRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$UpdateTaskRequestCWProxy get copyWith =>
      _$UpdateTaskRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UpdateTaskRequest _$UpdateTaskRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('UpdateTaskRequest', json, ($checkedConvert) {
      final val = UpdateTaskRequest(
        title: $checkedConvert('title', (v) => v as String?),
        kind: $checkedConvert(
          'kind',
          (v) => $enumDecodeNullable(_$TaskKindEnumMap, v),
        ),
        instructions: $checkedConvert('instructions', (v) => v as String?),
        lat: $checkedConvert('lat', (v) => v as num?),
        lon: $checkedConvert('lon', (v) => v as num?),
        radiusM: $checkedConvert('radiusM', (v) => (v as num?)?.toInt()),
        assigneeId: $checkedConvert('assigneeId', (v) => v as String?),
        dueAt: $checkedConvert(
          'dueAt',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
        status: $checkedConvert(
          'status',
          (v) => $enumDecodeNullable(_$UpdateTaskRequestStatusEnumEnumMap, v),
        ),
      );
      return val;
    });

Map<String, dynamic> _$UpdateTaskRequestToJson(UpdateTaskRequest instance) =>
    <String, dynamic>{
      'title': ?instance.title,
      'kind': ?_$TaskKindEnumMap[instance.kind],
      'instructions': ?instance.instructions,
      'lat': ?instance.lat,
      'lon': ?instance.lon,
      'radiusM': ?instance.radiusM,
      'assigneeId': ?instance.assigneeId,
      'dueAt': ?instance.dueAt?.toIso8601String(),
      'status': ?_$UpdateTaskRequestStatusEnumEnumMap[instance.status],
    };

const _$TaskKindEnumMap = {
  TaskKind.GENERAL: 'GENERAL',
  TaskKind.SEARCH_SEIZURE: 'SEARCH_SEIZURE',
  TaskKind.SCENE_VISIT: 'SCENE_VISIT',
};

const _$UpdateTaskRequestStatusEnumEnumMap = {
  UpdateTaskRequestStatusEnum.OPEN: 'OPEN',
  UpdateTaskRequestStatusEnum.CANCELLED: 'CANCELLED',
};
