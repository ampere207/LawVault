// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_task_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CreateTaskRequestCWProxy {
  CreateTaskRequest title(String title);

  CreateTaskRequest kind(TaskKind? kind);

  CreateTaskRequest instructions(String? instructions);

  CreateTaskRequest lat(num lat);

  CreateTaskRequest lon(num lon);

  CreateTaskRequest radiusM(int? radiusM);

  CreateTaskRequest assigneeId(String? assigneeId);

  CreateTaskRequest dueAt(DateTime? dueAt);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CreateTaskRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CreateTaskRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  CreateTaskRequest call({
    String title,
    TaskKind? kind,
    String? instructions,
    num lat,
    num lon,
    int? radiusM,
    String? assigneeId,
    DateTime? dueAt,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCreateTaskRequest.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCreateTaskRequest.copyWith.fieldName(...)`
class _$CreateTaskRequestCWProxyImpl implements _$CreateTaskRequestCWProxy {
  const _$CreateTaskRequestCWProxyImpl(this._value);

  final CreateTaskRequest _value;

  @override
  CreateTaskRequest title(String title) => this(title: title);

  @override
  CreateTaskRequest kind(TaskKind? kind) => this(kind: kind);

  @override
  CreateTaskRequest instructions(String? instructions) =>
      this(instructions: instructions);

  @override
  CreateTaskRequest lat(num lat) => this(lat: lat);

  @override
  CreateTaskRequest lon(num lon) => this(lon: lon);

  @override
  CreateTaskRequest radiusM(int? radiusM) => this(radiusM: radiusM);

  @override
  CreateTaskRequest assigneeId(String? assigneeId) =>
      this(assigneeId: assigneeId);

  @override
  CreateTaskRequest dueAt(DateTime? dueAt) => this(dueAt: dueAt);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CreateTaskRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CreateTaskRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  CreateTaskRequest call({
    Object? title = const $CopyWithPlaceholder(),
    Object? kind = const $CopyWithPlaceholder(),
    Object? instructions = const $CopyWithPlaceholder(),
    Object? lat = const $CopyWithPlaceholder(),
    Object? lon = const $CopyWithPlaceholder(),
    Object? radiusM = const $CopyWithPlaceholder(),
    Object? assigneeId = const $CopyWithPlaceholder(),
    Object? dueAt = const $CopyWithPlaceholder(),
  }) {
    return CreateTaskRequest(
      title: title == const $CopyWithPlaceholder()
          ? _value.title
          // ignore: cast_nullable_to_non_nullable
          : title as String,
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
          : lat as num,
      lon: lon == const $CopyWithPlaceholder()
          ? _value.lon
          // ignore: cast_nullable_to_non_nullable
          : lon as num,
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
    );
  }
}

extension $CreateTaskRequestCopyWith on CreateTaskRequest {
  /// Returns a callable class that can be used as follows: `instanceOfCreateTaskRequest.copyWith(...)` or like so:`instanceOfCreateTaskRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CreateTaskRequestCWProxy get copyWith =>
      _$CreateTaskRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreateTaskRequest _$CreateTaskRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CreateTaskRequest', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['title', 'lat', 'lon']);
      final val = CreateTaskRequest(
        title: $checkedConvert('title', (v) => v as String),
        kind: $checkedConvert(
          'kind',
          (v) => $enumDecodeNullable(_$TaskKindEnumMap, v) ?? TaskKind.GENERAL,
        ),
        instructions: $checkedConvert('instructions', (v) => v as String?),
        lat: $checkedConvert('lat', (v) => v as num),
        lon: $checkedConvert('lon', (v) => v as num),
        radiusM: $checkedConvert('radiusM', (v) => (v as num?)?.toInt() ?? 100),
        assigneeId: $checkedConvert('assigneeId', (v) => v as String?),
        dueAt: $checkedConvert(
          'dueAt',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
      );
      return val;
    });

Map<String, dynamic> _$CreateTaskRequestToJson(CreateTaskRequest instance) =>
    <String, dynamic>{
      'title': instance.title,
      'kind': ?_$TaskKindEnumMap[instance.kind],
      'instructions': ?instance.instructions,
      'lat': instance.lat,
      'lon': instance.lon,
      'radiusM': ?instance.radiusM,
      'assigneeId': ?instance.assigneeId,
      'dueAt': ?instance.dueAt?.toIso8601String(),
    };

const _$TaskKindEnumMap = {
  TaskKind.GENERAL: 'GENERAL',
  TaskKind.SEARCH_SEIZURE: 'SEARCH_SEIZURE',
  TaskKind.SCENE_VISIT: 'SCENE_VISIT',
};
