// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stored_copy.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$StoredCopyCWProxy {
  StoredCopy id(String id);

  StoredCopy evidenceId(String evidenceId);

  StoredCopy evidenceCode(String evidenceCode);

  StoredCopy backend(StoredCopyBackendEnum backend);

  StoredCopy isPrimary(bool isPrimary);

  StoredCopy state(CopyState state);

  StoredCopy stateSince(DateTime? stateSince);

  StoredCopy lastCheckedAt(DateTime? lastCheckedAt);

  StoredCopy lastVerifiedAt(DateTime? lastVerifiedAt);

  StoredCopy recoverable(bool recoverable);

  StoredCopy pendingRecoveryId(String? pendingRecoveryId);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `StoredCopy(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// StoredCopy(...).copyWith(id: 12, name: "My name")
  /// ````
  StoredCopy call({
    String id,
    String evidenceId,
    String evidenceCode,
    StoredCopyBackendEnum backend,
    bool isPrimary,
    CopyState state,
    DateTime? stateSince,
    DateTime? lastCheckedAt,
    DateTime? lastVerifiedAt,
    bool recoverable,
    String? pendingRecoveryId,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfStoredCopy.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfStoredCopy.copyWith.fieldName(...)`
class _$StoredCopyCWProxyImpl implements _$StoredCopyCWProxy {
  const _$StoredCopyCWProxyImpl(this._value);

  final StoredCopy _value;

  @override
  StoredCopy id(String id) => this(id: id);

  @override
  StoredCopy evidenceId(String evidenceId) => this(evidenceId: evidenceId);

  @override
  StoredCopy evidenceCode(String evidenceCode) =>
      this(evidenceCode: evidenceCode);

  @override
  StoredCopy backend(StoredCopyBackendEnum backend) => this(backend: backend);

  @override
  StoredCopy isPrimary(bool isPrimary) => this(isPrimary: isPrimary);

  @override
  StoredCopy state(CopyState state) => this(state: state);

  @override
  StoredCopy stateSince(DateTime? stateSince) => this(stateSince: stateSince);

  @override
  StoredCopy lastCheckedAt(DateTime? lastCheckedAt) =>
      this(lastCheckedAt: lastCheckedAt);

  @override
  StoredCopy lastVerifiedAt(DateTime? lastVerifiedAt) =>
      this(lastVerifiedAt: lastVerifiedAt);

  @override
  StoredCopy recoverable(bool recoverable) => this(recoverable: recoverable);

  @override
  StoredCopy pendingRecoveryId(String? pendingRecoveryId) =>
      this(pendingRecoveryId: pendingRecoveryId);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `StoredCopy(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// StoredCopy(...).copyWith(id: 12, name: "My name")
  /// ````
  StoredCopy call({
    Object? id = const $CopyWithPlaceholder(),
    Object? evidenceId = const $CopyWithPlaceholder(),
    Object? evidenceCode = const $CopyWithPlaceholder(),
    Object? backend = const $CopyWithPlaceholder(),
    Object? isPrimary = const $CopyWithPlaceholder(),
    Object? state = const $CopyWithPlaceholder(),
    Object? stateSince = const $CopyWithPlaceholder(),
    Object? lastCheckedAt = const $CopyWithPlaceholder(),
    Object? lastVerifiedAt = const $CopyWithPlaceholder(),
    Object? recoverable = const $CopyWithPlaceholder(),
    Object? pendingRecoveryId = const $CopyWithPlaceholder(),
  }) {
    return StoredCopy(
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
      backend: backend == const $CopyWithPlaceholder()
          ? _value.backend
          // ignore: cast_nullable_to_non_nullable
          : backend as StoredCopyBackendEnum,
      isPrimary: isPrimary == const $CopyWithPlaceholder()
          ? _value.isPrimary
          // ignore: cast_nullable_to_non_nullable
          : isPrimary as bool,
      state: state == const $CopyWithPlaceholder()
          ? _value.state
          // ignore: cast_nullable_to_non_nullable
          : state as CopyState,
      stateSince: stateSince == const $CopyWithPlaceholder()
          ? _value.stateSince
          // ignore: cast_nullable_to_non_nullable
          : stateSince as DateTime?,
      lastCheckedAt: lastCheckedAt == const $CopyWithPlaceholder()
          ? _value.lastCheckedAt
          // ignore: cast_nullable_to_non_nullable
          : lastCheckedAt as DateTime?,
      lastVerifiedAt: lastVerifiedAt == const $CopyWithPlaceholder()
          ? _value.lastVerifiedAt
          // ignore: cast_nullable_to_non_nullable
          : lastVerifiedAt as DateTime?,
      recoverable: recoverable == const $CopyWithPlaceholder()
          ? _value.recoverable
          // ignore: cast_nullable_to_non_nullable
          : recoverable as bool,
      pendingRecoveryId: pendingRecoveryId == const $CopyWithPlaceholder()
          ? _value.pendingRecoveryId
          // ignore: cast_nullable_to_non_nullable
          : pendingRecoveryId as String?,
    );
  }
}

extension $StoredCopyCopyWith on StoredCopy {
  /// Returns a callable class that can be used as follows: `instanceOfStoredCopy.copyWith(...)` or like so:`instanceOfStoredCopy.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$StoredCopyCWProxy get copyWith => _$StoredCopyCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StoredCopy _$StoredCopyFromJson(Map<String, dynamic> json) =>
    $checkedCreate('StoredCopy', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'evidenceId',
          'evidenceCode',
          'backend',
          'isPrimary',
          'state',
          'stateSince',
          'lastCheckedAt',
          'lastVerifiedAt',
          'recoverable',
          'pendingRecoveryId',
        ],
      );
      final val = StoredCopy(
        id: $checkedConvert('id', (v) => v as String),
        evidenceId: $checkedConvert('evidenceId', (v) => v as String),
        evidenceCode: $checkedConvert('evidenceCode', (v) => v as String),
        backend: $checkedConvert(
          'backend',
          (v) => $enumDecode(_$StoredCopyBackendEnumEnumMap, v),
        ),
        isPrimary: $checkedConvert('isPrimary', (v) => v as bool),
        state: $checkedConvert(
          'state',
          (v) => $enumDecode(_$CopyStateEnumMap, v),
        ),
        stateSince: $checkedConvert(
          'stateSince',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
        lastCheckedAt: $checkedConvert(
          'lastCheckedAt',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
        lastVerifiedAt: $checkedConvert(
          'lastVerifiedAt',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
        recoverable: $checkedConvert('recoverable', (v) => v as bool),
        pendingRecoveryId: $checkedConvert(
          'pendingRecoveryId',
          (v) => v as String?,
        ),
      );
      return val;
    });

Map<String, dynamic> _$StoredCopyToJson(StoredCopy instance) =>
    <String, dynamic>{
      'id': instance.id,
      'evidenceId': instance.evidenceId,
      'evidenceCode': instance.evidenceCode,
      'backend': _$StoredCopyBackendEnumEnumMap[instance.backend]!,
      'isPrimary': instance.isPrimary,
      'state': _$CopyStateEnumMap[instance.state]!,
      'stateSince': instance.stateSince?.toIso8601String(),
      'lastCheckedAt': instance.lastCheckedAt?.toIso8601String(),
      'lastVerifiedAt': instance.lastVerifiedAt?.toIso8601String(),
      'recoverable': instance.recoverable,
      'pendingRecoveryId': instance.pendingRecoveryId,
    };

const _$StoredCopyBackendEnumEnumMap = {
  StoredCopyBackendEnum.IPFS: 'IPFS',
  StoredCopyBackendEnum.S3: 'S3',
  StoredCopyBackendEnum.LOCAL: 'LOCAL',
};

const _$CopyStateEnumMap = {
  CopyState.HEALTHY: 'HEALTHY',
  CopyState.UNAVAILABLE: 'UNAVAILABLE',
  CopyState.MISSING: 'MISSING',
  CopyState.CORRUPT: 'CORRUPT',
};
