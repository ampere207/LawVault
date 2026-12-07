// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dossier_manifest_file_signature.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$DossierManifestFileSignatureCWProxy {
  DossierManifestFileSignature alg(DossierManifestFileSignatureAlgEnum alg);

  DossierManifestFileSignature kid(String kid);

  DossierManifestFileSignature value(String value);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `DossierManifestFileSignature(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// DossierManifestFileSignature(...).copyWith(id: 12, name: "My name")
  /// ````
  DossierManifestFileSignature call({
    DossierManifestFileSignatureAlgEnum alg,
    String kid,
    String value,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfDossierManifestFileSignature.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfDossierManifestFileSignature.copyWith.fieldName(...)`
class _$DossierManifestFileSignatureCWProxyImpl
    implements _$DossierManifestFileSignatureCWProxy {
  const _$DossierManifestFileSignatureCWProxyImpl(this._value);

  final DossierManifestFileSignature _value;

  @override
  DossierManifestFileSignature alg(DossierManifestFileSignatureAlgEnum alg) =>
      this(alg: alg);

  @override
  DossierManifestFileSignature kid(String kid) => this(kid: kid);

  @override
  DossierManifestFileSignature value(String value) => this(value: value);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `DossierManifestFileSignature(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// DossierManifestFileSignature(...).copyWith(id: 12, name: "My name")
  /// ````
  DossierManifestFileSignature call({
    Object? alg = const $CopyWithPlaceholder(),
    Object? kid = const $CopyWithPlaceholder(),
    Object? value = const $CopyWithPlaceholder(),
  }) {
    return DossierManifestFileSignature(
      alg: alg == const $CopyWithPlaceholder()
          ? _value.alg
          // ignore: cast_nullable_to_non_nullable
          : alg as DossierManifestFileSignatureAlgEnum,
      kid: kid == const $CopyWithPlaceholder()
          ? _value.kid
          // ignore: cast_nullable_to_non_nullable
          : kid as String,
      value: value == const $CopyWithPlaceholder()
          ? _value.value
          // ignore: cast_nullable_to_non_nullable
          : value as String,
    );
  }
}

extension $DossierManifestFileSignatureCopyWith
    on DossierManifestFileSignature {
  /// Returns a callable class that can be used as follows: `instanceOfDossierManifestFileSignature.copyWith(...)` or like so:`instanceOfDossierManifestFileSignature.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$DossierManifestFileSignatureCWProxy get copyWith =>
      _$DossierManifestFileSignatureCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DossierManifestFileSignature _$DossierManifestFileSignatureFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('DossierManifestFileSignature', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['alg', 'kid', 'value']);
  final val = DossierManifestFileSignature(
    alg: $checkedConvert(
      'alg',
      (v) => $enumDecode(_$DossierManifestFileSignatureAlgEnumEnumMap, v),
    ),
    kid: $checkedConvert('kid', (v) => v as String),
    value: $checkedConvert('value', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$DossierManifestFileSignatureToJson(
  DossierManifestFileSignature instance,
) => <String, dynamic>{
  'alg': _$DossierManifestFileSignatureAlgEnumEnumMap[instance.alg]!,
  'kid': instance.kid,
  'value': instance.value,
};

const _$DossierManifestFileSignatureAlgEnumEnumMap = {
  DossierManifestFileSignatureAlgEnum.ed25519: 'Ed25519',
};
