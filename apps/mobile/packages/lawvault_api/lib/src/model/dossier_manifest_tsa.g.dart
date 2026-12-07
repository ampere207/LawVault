// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dossier_manifest_tsa.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$DossierManifestTsaCWProxy {
  DossierManifestTsa name(String name);

  DossierManifestTsa genTime(DateTime genTime);

  DossierManifestTsa tokenSha256(String tokenSha256);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `DossierManifestTsa(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// DossierManifestTsa(...).copyWith(id: 12, name: "My name")
  /// ````
  DossierManifestTsa call({String name, DateTime genTime, String tokenSha256});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfDossierManifestTsa.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfDossierManifestTsa.copyWith.fieldName(...)`
class _$DossierManifestTsaCWProxyImpl implements _$DossierManifestTsaCWProxy {
  const _$DossierManifestTsaCWProxyImpl(this._value);

  final DossierManifestTsa _value;

  @override
  DossierManifestTsa name(String name) => this(name: name);

  @override
  DossierManifestTsa genTime(DateTime genTime) => this(genTime: genTime);

  @override
  DossierManifestTsa tokenSha256(String tokenSha256) =>
      this(tokenSha256: tokenSha256);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `DossierManifestTsa(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// DossierManifestTsa(...).copyWith(id: 12, name: "My name")
  /// ````
  DossierManifestTsa call({
    Object? name = const $CopyWithPlaceholder(),
    Object? genTime = const $CopyWithPlaceholder(),
    Object? tokenSha256 = const $CopyWithPlaceholder(),
  }) {
    return DossierManifestTsa(
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
      genTime: genTime == const $CopyWithPlaceholder()
          ? _value.genTime
          // ignore: cast_nullable_to_non_nullable
          : genTime as DateTime,
      tokenSha256: tokenSha256 == const $CopyWithPlaceholder()
          ? _value.tokenSha256
          // ignore: cast_nullable_to_non_nullable
          : tokenSha256 as String,
    );
  }
}

extension $DossierManifestTsaCopyWith on DossierManifestTsa {
  /// Returns a callable class that can be used as follows: `instanceOfDossierManifestTsa.copyWith(...)` or like so:`instanceOfDossierManifestTsa.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$DossierManifestTsaCWProxy get copyWith =>
      _$DossierManifestTsaCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DossierManifestTsa _$DossierManifestTsaFromJson(Map<String, dynamic> json) =>
    $checkedCreate('DossierManifestTsa', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['name', 'genTime', 'tokenSha256']);
      final val = DossierManifestTsa(
        name: $checkedConvert('name', (v) => v as String),
        genTime: $checkedConvert('genTime', (v) => DateTime.parse(v as String)),
        tokenSha256: $checkedConvert('tokenSha256', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$DossierManifestTsaToJson(DossierManifestTsa instance) =>
    <String, dynamic>{
      'name': instance.name,
      'genTime': instance.genTime.toIso8601String(),
      'tokenSha256': instance.tokenSha256,
    };
