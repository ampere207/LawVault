// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'storage_copy.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$StorageCopyCWProxy {
  StorageCopy backend(StorageCopyBackendEnum backend);

  StorageCopy isPrimary(bool isPrimary);

  StorageCopy locator(String locator);

  StorageCopy ciphertextSha256(String ciphertextSha256);

  StorageCopy state(StorageCopyStateEnum state);

  StorageCopy lastVerifiedAt(DateTime? lastVerifiedAt);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `StorageCopy(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// StorageCopy(...).copyWith(id: 12, name: "My name")
  /// ````
  StorageCopy call({
    StorageCopyBackendEnum backend,
    bool isPrimary,
    String locator,
    String ciphertextSha256,
    StorageCopyStateEnum state,
    DateTime? lastVerifiedAt,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfStorageCopy.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfStorageCopy.copyWith.fieldName(...)`
class _$StorageCopyCWProxyImpl implements _$StorageCopyCWProxy {
  const _$StorageCopyCWProxyImpl(this._value);

  final StorageCopy _value;

  @override
  StorageCopy backend(StorageCopyBackendEnum backend) => this(backend: backend);

  @override
  StorageCopy isPrimary(bool isPrimary) => this(isPrimary: isPrimary);

  @override
  StorageCopy locator(String locator) => this(locator: locator);

  @override
  StorageCopy ciphertextSha256(String ciphertextSha256) =>
      this(ciphertextSha256: ciphertextSha256);

  @override
  StorageCopy state(StorageCopyStateEnum state) => this(state: state);

  @override
  StorageCopy lastVerifiedAt(DateTime? lastVerifiedAt) =>
      this(lastVerifiedAt: lastVerifiedAt);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `StorageCopy(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// StorageCopy(...).copyWith(id: 12, name: "My name")
  /// ````
  StorageCopy call({
    Object? backend = const $CopyWithPlaceholder(),
    Object? isPrimary = const $CopyWithPlaceholder(),
    Object? locator = const $CopyWithPlaceholder(),
    Object? ciphertextSha256 = const $CopyWithPlaceholder(),
    Object? state = const $CopyWithPlaceholder(),
    Object? lastVerifiedAt = const $CopyWithPlaceholder(),
  }) {
    return StorageCopy(
      backend: backend == const $CopyWithPlaceholder()
          ? _value.backend
          // ignore: cast_nullable_to_non_nullable
          : backend as StorageCopyBackendEnum,
      isPrimary: isPrimary == const $CopyWithPlaceholder()
          ? _value.isPrimary
          // ignore: cast_nullable_to_non_nullable
          : isPrimary as bool,
      locator: locator == const $CopyWithPlaceholder()
          ? _value.locator
          // ignore: cast_nullable_to_non_nullable
          : locator as String,
      ciphertextSha256: ciphertextSha256 == const $CopyWithPlaceholder()
          ? _value.ciphertextSha256
          // ignore: cast_nullable_to_non_nullable
          : ciphertextSha256 as String,
      state: state == const $CopyWithPlaceholder()
          ? _value.state
          // ignore: cast_nullable_to_non_nullable
          : state as StorageCopyStateEnum,
      lastVerifiedAt: lastVerifiedAt == const $CopyWithPlaceholder()
          ? _value.lastVerifiedAt
          // ignore: cast_nullable_to_non_nullable
          : lastVerifiedAt as DateTime?,
    );
  }
}

extension $StorageCopyCopyWith on StorageCopy {
  /// Returns a callable class that can be used as follows: `instanceOfStorageCopy.copyWith(...)` or like so:`instanceOfStorageCopy.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$StorageCopyCWProxy get copyWith => _$StorageCopyCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StorageCopy _$StorageCopyFromJson(Map<String, dynamic> json) => $checkedCreate(
  'StorageCopy',
  json,
  ($checkedConvert) {
    $checkKeys(
      json,
      requiredKeys: const [
        'backend',
        'isPrimary',
        'locator',
        'ciphertextSha256',
        'state',
        'lastVerifiedAt',
      ],
    );
    final val = StorageCopy(
      backend: $checkedConvert(
        'backend',
        (v) => $enumDecode(_$StorageCopyBackendEnumEnumMap, v),
      ),
      isPrimary: $checkedConvert('isPrimary', (v) => v as bool),
      locator: $checkedConvert('locator', (v) => v as String),
      ciphertextSha256: $checkedConvert('ciphertextSha256', (v) => v as String),
      state: $checkedConvert(
        'state',
        (v) => $enumDecode(_$StorageCopyStateEnumEnumMap, v),
      ),
      lastVerifiedAt: $checkedConvert(
        'lastVerifiedAt',
        (v) => v == null ? null : DateTime.parse(v as String),
      ),
    );
    return val;
  },
);

Map<String, dynamic> _$StorageCopyToJson(StorageCopy instance) =>
    <String, dynamic>{
      'backend': _$StorageCopyBackendEnumEnumMap[instance.backend]!,
      'isPrimary': instance.isPrimary,
      'locator': instance.locator,
      'ciphertextSha256': instance.ciphertextSha256,
      'state': _$StorageCopyStateEnumEnumMap[instance.state]!,
      'lastVerifiedAt': instance.lastVerifiedAt?.toIso8601String(),
    };

const _$StorageCopyBackendEnumEnumMap = {
  StorageCopyBackendEnum.IPFS: 'IPFS',
  StorageCopyBackendEnum.S3: 'S3',
  StorageCopyBackendEnum.LOCAL: 'LOCAL',
};

const _$StorageCopyStateEnumEnumMap = {
  StorageCopyStateEnum.HEALTHY: 'HEALTHY',
  StorageCopyStateEnum.UNAVAILABLE: 'UNAVAILABLE',
  StorageCopyStateEnum.MISSING: 'MISSING',
  StorageCopyStateEnum.CORRUPT: 'CORRUPT',
};
