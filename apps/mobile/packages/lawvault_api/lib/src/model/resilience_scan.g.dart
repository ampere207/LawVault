// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'resilience_scan.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ResilienceScanCWProxy {
  ResilienceScan id(String id);

  ResilienceScan kind(ResilienceScanKindEnum kind);

  ResilienceScan trigger(ResilienceScanTriggerEnum trigger);

  ResilienceScan startedAt(DateTime startedAt);

  ResilienceScan finishedAt(DateTime finishedAt);

  ResilienceScan objects(int objects);

  ResilienceScan healthy(int healthy);

  ResilienceScan unavailable(int unavailable);

  ResilienceScan missing(int missing);

  ResilienceScan corrupt(int corrupt);

  ResilienceScan changed(int changed);

  ResilienceScan durationMs(int durationMs);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ResilienceScan(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ResilienceScan(...).copyWith(id: 12, name: "My name")
  /// ````
  ResilienceScan call({
    String id,
    ResilienceScanKindEnum kind,
    ResilienceScanTriggerEnum trigger,
    DateTime startedAt,
    DateTime finishedAt,
    int objects,
    int healthy,
    int unavailable,
    int missing,
    int corrupt,
    int changed,
    int durationMs,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfResilienceScan.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfResilienceScan.copyWith.fieldName(...)`
class _$ResilienceScanCWProxyImpl implements _$ResilienceScanCWProxy {
  const _$ResilienceScanCWProxyImpl(this._value);

  final ResilienceScan _value;

  @override
  ResilienceScan id(String id) => this(id: id);

  @override
  ResilienceScan kind(ResilienceScanKindEnum kind) => this(kind: kind);

  @override
  ResilienceScan trigger(ResilienceScanTriggerEnum trigger) =>
      this(trigger: trigger);

  @override
  ResilienceScan startedAt(DateTime startedAt) => this(startedAt: startedAt);

  @override
  ResilienceScan finishedAt(DateTime finishedAt) =>
      this(finishedAt: finishedAt);

  @override
  ResilienceScan objects(int objects) => this(objects: objects);

  @override
  ResilienceScan healthy(int healthy) => this(healthy: healthy);

  @override
  ResilienceScan unavailable(int unavailable) => this(unavailable: unavailable);

  @override
  ResilienceScan missing(int missing) => this(missing: missing);

  @override
  ResilienceScan corrupt(int corrupt) => this(corrupt: corrupt);

  @override
  ResilienceScan changed(int changed) => this(changed: changed);

  @override
  ResilienceScan durationMs(int durationMs) => this(durationMs: durationMs);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ResilienceScan(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ResilienceScan(...).copyWith(id: 12, name: "My name")
  /// ````
  ResilienceScan call({
    Object? id = const $CopyWithPlaceholder(),
    Object? kind = const $CopyWithPlaceholder(),
    Object? trigger = const $CopyWithPlaceholder(),
    Object? startedAt = const $CopyWithPlaceholder(),
    Object? finishedAt = const $CopyWithPlaceholder(),
    Object? objects = const $CopyWithPlaceholder(),
    Object? healthy = const $CopyWithPlaceholder(),
    Object? unavailable = const $CopyWithPlaceholder(),
    Object? missing = const $CopyWithPlaceholder(),
    Object? corrupt = const $CopyWithPlaceholder(),
    Object? changed = const $CopyWithPlaceholder(),
    Object? durationMs = const $CopyWithPlaceholder(),
  }) {
    return ResilienceScan(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      kind: kind == const $CopyWithPlaceholder()
          ? _value.kind
          // ignore: cast_nullable_to_non_nullable
          : kind as ResilienceScanKindEnum,
      trigger: trigger == const $CopyWithPlaceholder()
          ? _value.trigger
          // ignore: cast_nullable_to_non_nullable
          : trigger as ResilienceScanTriggerEnum,
      startedAt: startedAt == const $CopyWithPlaceholder()
          ? _value.startedAt
          // ignore: cast_nullable_to_non_nullable
          : startedAt as DateTime,
      finishedAt: finishedAt == const $CopyWithPlaceholder()
          ? _value.finishedAt
          // ignore: cast_nullable_to_non_nullable
          : finishedAt as DateTime,
      objects: objects == const $CopyWithPlaceholder()
          ? _value.objects
          // ignore: cast_nullable_to_non_nullable
          : objects as int,
      healthy: healthy == const $CopyWithPlaceholder()
          ? _value.healthy
          // ignore: cast_nullable_to_non_nullable
          : healthy as int,
      unavailable: unavailable == const $CopyWithPlaceholder()
          ? _value.unavailable
          // ignore: cast_nullable_to_non_nullable
          : unavailable as int,
      missing: missing == const $CopyWithPlaceholder()
          ? _value.missing
          // ignore: cast_nullable_to_non_nullable
          : missing as int,
      corrupt: corrupt == const $CopyWithPlaceholder()
          ? _value.corrupt
          // ignore: cast_nullable_to_non_nullable
          : corrupt as int,
      changed: changed == const $CopyWithPlaceholder()
          ? _value.changed
          // ignore: cast_nullable_to_non_nullable
          : changed as int,
      durationMs: durationMs == const $CopyWithPlaceholder()
          ? _value.durationMs
          // ignore: cast_nullable_to_non_nullable
          : durationMs as int,
    );
  }
}

extension $ResilienceScanCopyWith on ResilienceScan {
  /// Returns a callable class that can be used as follows: `instanceOfResilienceScan.copyWith(...)` or like so:`instanceOfResilienceScan.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ResilienceScanCWProxy get copyWith => _$ResilienceScanCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ResilienceScan _$ResilienceScanFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ResilienceScan', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'kind',
          'trigger',
          'startedAt',
          'finishedAt',
          'objects',
          'healthy',
          'unavailable',
          'missing',
          'corrupt',
          'changed',
          'durationMs',
        ],
      );
      final val = ResilienceScan(
        id: $checkedConvert('id', (v) => v as String),
        kind: $checkedConvert(
          'kind',
          (v) => $enumDecode(_$ResilienceScanKindEnumEnumMap, v),
        ),
        trigger: $checkedConvert(
          'trigger',
          (v) => $enumDecode(_$ResilienceScanTriggerEnumEnumMap, v),
        ),
        startedAt: $checkedConvert(
          'startedAt',
          (v) => DateTime.parse(v as String),
        ),
        finishedAt: $checkedConvert(
          'finishedAt',
          (v) => DateTime.parse(v as String),
        ),
        objects: $checkedConvert('objects', (v) => (v as num).toInt()),
        healthy: $checkedConvert('healthy', (v) => (v as num).toInt()),
        unavailable: $checkedConvert('unavailable', (v) => (v as num).toInt()),
        missing: $checkedConvert('missing', (v) => (v as num).toInt()),
        corrupt: $checkedConvert('corrupt', (v) => (v as num).toInt()),
        changed: $checkedConvert('changed', (v) => (v as num).toInt()),
        durationMs: $checkedConvert('durationMs', (v) => (v as num).toInt()),
      );
      return val;
    });

Map<String, dynamic> _$ResilienceScanToJson(ResilienceScan instance) =>
    <String, dynamic>{
      'id': instance.id,
      'kind': _$ResilienceScanKindEnumEnumMap[instance.kind]!,
      'trigger': _$ResilienceScanTriggerEnumEnumMap[instance.trigger]!,
      'startedAt': instance.startedAt.toIso8601String(),
      'finishedAt': instance.finishedAt.toIso8601String(),
      'objects': instance.objects,
      'healthy': instance.healthy,
      'unavailable': instance.unavailable,
      'missing': instance.missing,
      'corrupt': instance.corrupt,
      'changed': instance.changed,
      'durationMs': instance.durationMs,
    };

const _$ResilienceScanKindEnumEnumMap = {
  ResilienceScanKindEnum.AVAILABILITY: 'AVAILABILITY',
  ResilienceScanKindEnum.INTEGRITY: 'INTEGRITY',
};

const _$ResilienceScanTriggerEnumEnumMap = {
  ResilienceScanTriggerEnum.SCHEDULED: 'SCHEDULED',
  ResilienceScanTriggerEnum.MANUAL: 'MANUAL',
  ResilienceScanTriggerEnum.RECOVERY: 'RECOVERY',
  ResilienceScanTriggerEnum.INGEST: 'INGEST',
  ResilienceScanTriggerEnum.ON_ACCESS: 'ON_ACCESS',
};
