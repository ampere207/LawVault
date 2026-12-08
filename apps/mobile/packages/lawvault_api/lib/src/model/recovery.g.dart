// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recovery.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RecoveryCWProxy {
  Recovery id(String id);

  Recovery evidenceId(String evidenceId);

  Recovery evidenceCode(String evidenceCode);

  Recovery storageObjectId(String storageObjectId);

  Recovery backend(RecoveryBackendEnum backend);

  Recovery condition(CopyState condition);

  Recovery reason(String reason);

  Recovery status(RecoveryStatus status);

  Recovery requestedBy(PersonRef? requestedBy);

  Recovery requestedAt(DateTime requestedAt);

  Recovery decidedBy(PersonRef? decidedBy);

  Recovery decidedAt(DateTime? decidedAt);

  Recovery decisionNote(String? decisionNote);

  Recovery newStorageObjectId(String? newStorageObjectId);

  Recovery recoveredSha256(String? recoveredSha256);

  Recovery failureCode(String? failureCode);

  Recovery executedAt(DateTime? executedAt);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Recovery(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Recovery(...).copyWith(id: 12, name: "My name")
  /// ````
  Recovery call({
    String id,
    String evidenceId,
    String evidenceCode,
    String storageObjectId,
    RecoveryBackendEnum backend,
    CopyState condition,
    String reason,
    RecoveryStatus status,
    PersonRef? requestedBy,
    DateTime requestedAt,
    PersonRef? decidedBy,
    DateTime? decidedAt,
    String? decisionNote,
    String? newStorageObjectId,
    String? recoveredSha256,
    String? failureCode,
    DateTime? executedAt,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRecovery.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRecovery.copyWith.fieldName(...)`
class _$RecoveryCWProxyImpl implements _$RecoveryCWProxy {
  const _$RecoveryCWProxyImpl(this._value);

  final Recovery _value;

  @override
  Recovery id(String id) => this(id: id);

  @override
  Recovery evidenceId(String evidenceId) => this(evidenceId: evidenceId);

  @override
  Recovery evidenceCode(String evidenceCode) =>
      this(evidenceCode: evidenceCode);

  @override
  Recovery storageObjectId(String storageObjectId) =>
      this(storageObjectId: storageObjectId);

  @override
  Recovery backend(RecoveryBackendEnum backend) => this(backend: backend);

  @override
  Recovery condition(CopyState condition) => this(condition: condition);

  @override
  Recovery reason(String reason) => this(reason: reason);

  @override
  Recovery status(RecoveryStatus status) => this(status: status);

  @override
  Recovery requestedBy(PersonRef? requestedBy) =>
      this(requestedBy: requestedBy);

  @override
  Recovery requestedAt(DateTime requestedAt) => this(requestedAt: requestedAt);

  @override
  Recovery decidedBy(PersonRef? decidedBy) => this(decidedBy: decidedBy);

  @override
  Recovery decidedAt(DateTime? decidedAt) => this(decidedAt: decidedAt);

  @override
  Recovery decisionNote(String? decisionNote) =>
      this(decisionNote: decisionNote);

  @override
  Recovery newStorageObjectId(String? newStorageObjectId) =>
      this(newStorageObjectId: newStorageObjectId);

  @override
  Recovery recoveredSha256(String? recoveredSha256) =>
      this(recoveredSha256: recoveredSha256);

  @override
  Recovery failureCode(String? failureCode) => this(failureCode: failureCode);

  @override
  Recovery executedAt(DateTime? executedAt) => this(executedAt: executedAt);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Recovery(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Recovery(...).copyWith(id: 12, name: "My name")
  /// ````
  Recovery call({
    Object? id = const $CopyWithPlaceholder(),
    Object? evidenceId = const $CopyWithPlaceholder(),
    Object? evidenceCode = const $CopyWithPlaceholder(),
    Object? storageObjectId = const $CopyWithPlaceholder(),
    Object? backend = const $CopyWithPlaceholder(),
    Object? condition = const $CopyWithPlaceholder(),
    Object? reason = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? requestedBy = const $CopyWithPlaceholder(),
    Object? requestedAt = const $CopyWithPlaceholder(),
    Object? decidedBy = const $CopyWithPlaceholder(),
    Object? decidedAt = const $CopyWithPlaceholder(),
    Object? decisionNote = const $CopyWithPlaceholder(),
    Object? newStorageObjectId = const $CopyWithPlaceholder(),
    Object? recoveredSha256 = const $CopyWithPlaceholder(),
    Object? failureCode = const $CopyWithPlaceholder(),
    Object? executedAt = const $CopyWithPlaceholder(),
  }) {
    return Recovery(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      evidenceId: evidenceId == const $CopyWithPlaceholder()
          ? _value.evidenceId
          // ignore: cast_nullable_to_non_nullable
          : evidenceId as String,
      evidenceCode: evidenceCode == const $CopyWithPlaceholder()
          ? _value.evidenceCode
          // ignore: cast_nullable_to_non_nullable
          : evidenceCode as String,
      storageObjectId: storageObjectId == const $CopyWithPlaceholder()
          ? _value.storageObjectId
          // ignore: cast_nullable_to_non_nullable
          : storageObjectId as String,
      backend: backend == const $CopyWithPlaceholder()
          ? _value.backend
          // ignore: cast_nullable_to_non_nullable
          : backend as RecoveryBackendEnum,
      condition: condition == const $CopyWithPlaceholder()
          ? _value.condition
          // ignore: cast_nullable_to_non_nullable
          : condition as CopyState,
      reason: reason == const $CopyWithPlaceholder()
          ? _value.reason
          // ignore: cast_nullable_to_non_nullable
          : reason as String,
      status: status == const $CopyWithPlaceholder()
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as RecoveryStatus,
      requestedBy: requestedBy == const $CopyWithPlaceholder()
          ? _value.requestedBy
          // ignore: cast_nullable_to_non_nullable
          : requestedBy as PersonRef?,
      requestedAt: requestedAt == const $CopyWithPlaceholder()
          ? _value.requestedAt
          // ignore: cast_nullable_to_non_nullable
          : requestedAt as DateTime,
      decidedBy: decidedBy == const $CopyWithPlaceholder()
          ? _value.decidedBy
          // ignore: cast_nullable_to_non_nullable
          : decidedBy as PersonRef?,
      decidedAt: decidedAt == const $CopyWithPlaceholder()
          ? _value.decidedAt
          // ignore: cast_nullable_to_non_nullable
          : decidedAt as DateTime?,
      decisionNote: decisionNote == const $CopyWithPlaceholder()
          ? _value.decisionNote
          // ignore: cast_nullable_to_non_nullable
          : decisionNote as String?,
      newStorageObjectId: newStorageObjectId == const $CopyWithPlaceholder()
          ? _value.newStorageObjectId
          // ignore: cast_nullable_to_non_nullable
          : newStorageObjectId as String?,
      recoveredSha256: recoveredSha256 == const $CopyWithPlaceholder()
          ? _value.recoveredSha256
          // ignore: cast_nullable_to_non_nullable
          : recoveredSha256 as String?,
      failureCode: failureCode == const $CopyWithPlaceholder()
          ? _value.failureCode
          // ignore: cast_nullable_to_non_nullable
          : failureCode as String?,
      executedAt: executedAt == const $CopyWithPlaceholder()
          ? _value.executedAt
          // ignore: cast_nullable_to_non_nullable
          : executedAt as DateTime?,
    );
  }
}

extension $RecoveryCopyWith on Recovery {
  /// Returns a callable class that can be used as follows: `instanceOfRecovery.copyWith(...)` or like so:`instanceOfRecovery.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RecoveryCWProxy get copyWith => _$RecoveryCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Recovery _$RecoveryFromJson(Map<String, dynamic> json) => $checkedCreate(
  'Recovery',
  json,
  ($checkedConvert) {
    $checkKeys(
      json,
      requiredKeys: const [
        'id',
        'evidenceId',
        'evidenceCode',
        'storageObjectId',
        'backend',
        'condition',
        'reason',
        'status',
        'requestedBy',
        'requestedAt',
        'decidedBy',
        'decidedAt',
        'decisionNote',
        'newStorageObjectId',
        'recoveredSha256',
        'failureCode',
        'executedAt',
      ],
    );
    final val = Recovery(
      id: $checkedConvert('id', (v) => v as String),
      evidenceId: $checkedConvert('evidenceId', (v) => v as String),
      evidenceCode: $checkedConvert('evidenceCode', (v) => v as String),
      storageObjectId: $checkedConvert('storageObjectId', (v) => v as String),
      backend: $checkedConvert(
        'backend',
        (v) => $enumDecode(_$RecoveryBackendEnumEnumMap, v),
      ),
      condition: $checkedConvert(
        'condition',
        (v) => $enumDecode(_$CopyStateEnumMap, v),
      ),
      reason: $checkedConvert('reason', (v) => v as String),
      status: $checkedConvert(
        'status',
        (v) => $enumDecode(_$RecoveryStatusEnumMap, v),
      ),
      requestedBy: $checkedConvert(
        'requestedBy',
        (v) => v == null ? null : PersonRef.fromJson(v as Map<String, dynamic>),
      ),
      requestedAt: $checkedConvert(
        'requestedAt',
        (v) => DateTime.parse(v as String),
      ),
      decidedBy: $checkedConvert(
        'decidedBy',
        (v) => v == null ? null : PersonRef.fromJson(v as Map<String, dynamic>),
      ),
      decidedAt: $checkedConvert(
        'decidedAt',
        (v) => v == null ? null : DateTime.parse(v as String),
      ),
      decisionNote: $checkedConvert('decisionNote', (v) => v as String?),
      newStorageObjectId: $checkedConvert(
        'newStorageObjectId',
        (v) => v as String?,
      ),
      recoveredSha256: $checkedConvert('recoveredSha256', (v) => v as String?),
      failureCode: $checkedConvert('failureCode', (v) => v as String?),
      executedAt: $checkedConvert(
        'executedAt',
        (v) => v == null ? null : DateTime.parse(v as String),
      ),
    );
    return val;
  },
);

Map<String, dynamic> _$RecoveryToJson(Recovery instance) => <String, dynamic>{
  'id': instance.id,
  'evidenceId': instance.evidenceId,
  'evidenceCode': instance.evidenceCode,
  'storageObjectId': instance.storageObjectId,
  'backend': _$RecoveryBackendEnumEnumMap[instance.backend]!,
  'condition': _$CopyStateEnumMap[instance.condition]!,
  'reason': instance.reason,
  'status': _$RecoveryStatusEnumMap[instance.status]!,
  'requestedBy': instance.requestedBy?.toJson(),
  'requestedAt': instance.requestedAt.toIso8601String(),
  'decidedBy': instance.decidedBy?.toJson(),
  'decidedAt': instance.decidedAt?.toIso8601String(),
  'decisionNote': instance.decisionNote,
  'newStorageObjectId': instance.newStorageObjectId,
  'recoveredSha256': instance.recoveredSha256,
  'failureCode': instance.failureCode,
  'executedAt': instance.executedAt?.toIso8601String(),
};

const _$RecoveryBackendEnumEnumMap = {
  RecoveryBackendEnum.IPFS: 'IPFS',
  RecoveryBackendEnum.S3: 'S3',
  RecoveryBackendEnum.LOCAL: 'LOCAL',
};

const _$CopyStateEnumMap = {
  CopyState.HEALTHY: 'HEALTHY',
  CopyState.UNAVAILABLE: 'UNAVAILABLE',
  CopyState.MISSING: 'MISSING',
  CopyState.CORRUPT: 'CORRUPT',
};

const _$RecoveryStatusEnumMap = {
  RecoveryStatus.PENDING: 'PENDING',
  RecoveryStatus.EXECUTED: 'EXECUTED',
  RecoveryStatus.FAILED: 'FAILED',
  RecoveryStatus.REJECTED: 'REJECTED',
};
