// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'integrity_check.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$IntegrityCheckCWProxy {
  IntegrityCheck id(String id);

  IntegrityCheck backend(IntegrityCheckBackendEnum? backend);

  IntegrityCheck trigger(IntegrityCheckTriggerEnum trigger);

  IntegrityCheck result(IntegrityCheckResultEnum result);

  IntegrityCheck scope(IntegrityCheckScopeEnum scope);

  IntegrityCheck detail(String? detail);

  IntegrityCheck durationMs(int durationMs);

  IntegrityCheck checkedAt(DateTime checkedAt);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `IntegrityCheck(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// IntegrityCheck(...).copyWith(id: 12, name: "My name")
  /// ````
  IntegrityCheck call({
    String id,
    IntegrityCheckBackendEnum? backend,
    IntegrityCheckTriggerEnum trigger,
    IntegrityCheckResultEnum result,
    IntegrityCheckScopeEnum scope,
    String? detail,
    int durationMs,
    DateTime checkedAt,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfIntegrityCheck.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfIntegrityCheck.copyWith.fieldName(...)`
class _$IntegrityCheckCWProxyImpl implements _$IntegrityCheckCWProxy {
  const _$IntegrityCheckCWProxyImpl(this._value);

  final IntegrityCheck _value;

  @override
  IntegrityCheck id(String id) => this(id: id);

  @override
  IntegrityCheck backend(IntegrityCheckBackendEnum? backend) =>
      this(backend: backend);

  @override
  IntegrityCheck trigger(IntegrityCheckTriggerEnum trigger) =>
      this(trigger: trigger);

  @override
  IntegrityCheck result(IntegrityCheckResultEnum result) =>
      this(result: result);

  @override
  IntegrityCheck scope(IntegrityCheckScopeEnum scope) => this(scope: scope);

  @override
  IntegrityCheck detail(String? detail) => this(detail: detail);

  @override
  IntegrityCheck durationMs(int durationMs) => this(durationMs: durationMs);

  @override
  IntegrityCheck checkedAt(DateTime checkedAt) => this(checkedAt: checkedAt);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `IntegrityCheck(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// IntegrityCheck(...).copyWith(id: 12, name: "My name")
  /// ````
  IntegrityCheck call({
    Object? id = const $CopyWithPlaceholder(),
    Object? backend = const $CopyWithPlaceholder(),
    Object? trigger = const $CopyWithPlaceholder(),
    Object? result = const $CopyWithPlaceholder(),
    Object? scope = const $CopyWithPlaceholder(),
    Object? detail = const $CopyWithPlaceholder(),
    Object? durationMs = const $CopyWithPlaceholder(),
    Object? checkedAt = const $CopyWithPlaceholder(),
  }) {
    return IntegrityCheck(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      backend: backend == const $CopyWithPlaceholder()
          ? _value.backend
          // ignore: cast_nullable_to_non_nullable
          : backend as IntegrityCheckBackendEnum?,
      trigger: trigger == const $CopyWithPlaceholder()
          ? _value.trigger
          // ignore: cast_nullable_to_non_nullable
          : trigger as IntegrityCheckTriggerEnum,
      result: result == const $CopyWithPlaceholder()
          ? _value.result
          // ignore: cast_nullable_to_non_nullable
          : result as IntegrityCheckResultEnum,
      scope: scope == const $CopyWithPlaceholder()
          ? _value.scope
          // ignore: cast_nullable_to_non_nullable
          : scope as IntegrityCheckScopeEnum,
      detail: detail == const $CopyWithPlaceholder()
          ? _value.detail
          // ignore: cast_nullable_to_non_nullable
          : detail as String?,
      durationMs: durationMs == const $CopyWithPlaceholder()
          ? _value.durationMs
          // ignore: cast_nullable_to_non_nullable
          : durationMs as int,
      checkedAt: checkedAt == const $CopyWithPlaceholder()
          ? _value.checkedAt
          // ignore: cast_nullable_to_non_nullable
          : checkedAt as DateTime,
    );
  }
}

extension $IntegrityCheckCopyWith on IntegrityCheck {
  /// Returns a callable class that can be used as follows: `instanceOfIntegrityCheck.copyWith(...)` or like so:`instanceOfIntegrityCheck.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$IntegrityCheckCWProxy get copyWith => _$IntegrityCheckCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

IntegrityCheck _$IntegrityCheckFromJson(Map<String, dynamic> json) =>
    $checkedCreate('IntegrityCheck', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'backend',
          'trigger',
          'result',
          'scope',
          'detail',
          'durationMs',
          'checkedAt',
        ],
      );
      final val = IntegrityCheck(
        id: $checkedConvert('id', (v) => v as String),
        backend: $checkedConvert(
          'backend',
          (v) => $enumDecodeNullable(_$IntegrityCheckBackendEnumEnumMap, v),
        ),
        trigger: $checkedConvert(
          'trigger',
          (v) => $enumDecode(_$IntegrityCheckTriggerEnumEnumMap, v),
        ),
        result: $checkedConvert(
          'result',
          (v) => $enumDecode(_$IntegrityCheckResultEnumEnumMap, v),
        ),
        scope: $checkedConvert(
          'scope',
          (v) => $enumDecode(_$IntegrityCheckScopeEnumEnumMap, v),
        ),
        detail: $checkedConvert('detail', (v) => v as String?),
        durationMs: $checkedConvert('durationMs', (v) => (v as num).toInt()),
        checkedAt: $checkedConvert(
          'checkedAt',
          (v) => DateTime.parse(v as String),
        ),
      );
      return val;
    });

Map<String, dynamic> _$IntegrityCheckToJson(IntegrityCheck instance) =>
    <String, dynamic>{
      'id': instance.id,
      'backend': _$IntegrityCheckBackendEnumEnumMap[instance.backend],
      'trigger': _$IntegrityCheckTriggerEnumEnumMap[instance.trigger]!,
      'result': _$IntegrityCheckResultEnumEnumMap[instance.result]!,
      'scope': _$IntegrityCheckScopeEnumEnumMap[instance.scope]!,
      'detail': instance.detail,
      'durationMs': instance.durationMs,
      'checkedAt': instance.checkedAt.toIso8601String(),
    };

const _$IntegrityCheckBackendEnumEnumMap = {
  IntegrityCheckBackendEnum.IPFS: 'IPFS',
  IntegrityCheckBackendEnum.S3: 'S3',
  IntegrityCheckBackendEnum.LOCAL: 'LOCAL',
};

const _$IntegrityCheckTriggerEnumEnumMap = {
  IntegrityCheckTriggerEnum.INGEST: 'INGEST',
  IntegrityCheckTriggerEnum.ON_ACCESS: 'ON_ACCESS',
  IntegrityCheckTriggerEnum.SCHEDULED: 'SCHEDULED',
  IntegrityCheckTriggerEnum.MANUAL: 'MANUAL',
  IntegrityCheckTriggerEnum.RECOVERY: 'RECOVERY',
};

const _$IntegrityCheckResultEnumEnumMap = {
  IntegrityCheckResultEnum.PASS: 'PASS',
  IntegrityCheckResultEnum.FAIL: 'FAIL',
  IntegrityCheckResultEnum.UNAVAILABLE: 'UNAVAILABLE',
};

const _$IntegrityCheckScopeEnumEnumMap = {
  IntegrityCheckScopeEnum.PLAINTEXT: 'PLAINTEXT',
  IntegrityCheckScopeEnum.CIPHERTEXT: 'CIPHERTEXT',
};
