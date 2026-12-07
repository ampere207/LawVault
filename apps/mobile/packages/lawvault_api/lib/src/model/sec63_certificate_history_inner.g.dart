// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sec63_certificate_history_inner.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$Sec63CertificateHistoryInnerCWProxy {
  Sec63CertificateHistoryInner version(int version);

  Sec63CertificateHistoryInner status(Sec63Status status);

  Sec63CertificateHistoryInner createdAt(DateTime createdAt);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Sec63CertificateHistoryInner(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Sec63CertificateHistoryInner(...).copyWith(id: 12, name: "My name")
  /// ````
  Sec63CertificateHistoryInner call({
    int version,
    Sec63Status status,
    DateTime createdAt,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfSec63CertificateHistoryInner.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfSec63CertificateHistoryInner.copyWith.fieldName(...)`
class _$Sec63CertificateHistoryInnerCWProxyImpl
    implements _$Sec63CertificateHistoryInnerCWProxy {
  const _$Sec63CertificateHistoryInnerCWProxyImpl(this._value);

  final Sec63CertificateHistoryInner _value;

  @override
  Sec63CertificateHistoryInner version(int version) => this(version: version);

  @override
  Sec63CertificateHistoryInner status(Sec63Status status) =>
      this(status: status);

  @override
  Sec63CertificateHistoryInner createdAt(DateTime createdAt) =>
      this(createdAt: createdAt);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Sec63CertificateHistoryInner(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Sec63CertificateHistoryInner(...).copyWith(id: 12, name: "My name")
  /// ````
  Sec63CertificateHistoryInner call({
    Object? version = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? createdAt = const $CopyWithPlaceholder(),
  }) {
    return Sec63CertificateHistoryInner(
      version: version == const $CopyWithPlaceholder()
          ? _value.version
          // ignore: cast_nullable_to_non_nullable
          : version as int,
      status: status == const $CopyWithPlaceholder()
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as Sec63Status,
      createdAt: createdAt == const $CopyWithPlaceholder()
          ? _value.createdAt
          // ignore: cast_nullable_to_non_nullable
          : createdAt as DateTime,
    );
  }
}

extension $Sec63CertificateHistoryInnerCopyWith
    on Sec63CertificateHistoryInner {
  /// Returns a callable class that can be used as follows: `instanceOfSec63CertificateHistoryInner.copyWith(...)` or like so:`instanceOfSec63CertificateHistoryInner.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$Sec63CertificateHistoryInnerCWProxy get copyWith =>
      _$Sec63CertificateHistoryInnerCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Sec63CertificateHistoryInner _$Sec63CertificateHistoryInnerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('Sec63CertificateHistoryInner', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['version', 'status', 'createdAt']);
  final val = Sec63CertificateHistoryInner(
    version: $checkedConvert('version', (v) => (v as num).toInt()),
    status: $checkedConvert(
      'status',
      (v) => $enumDecode(_$Sec63StatusEnumMap, v),
    ),
    createdAt: $checkedConvert('createdAt', (v) => DateTime.parse(v as String)),
  );
  return val;
});

Map<String, dynamic> _$Sec63CertificateHistoryInnerToJson(
  Sec63CertificateHistoryInner instance,
) => <String, dynamic>{
  'version': instance.version,
  'status': _$Sec63StatusEnumMap[instance.status]!,
  'createdAt': instance.createdAt.toIso8601String(),
};

const _$Sec63StatusEnumMap = {
  Sec63Status.DRAFT: 'DRAFT',
  Sec63Status.FINAL: 'FINAL',
};
