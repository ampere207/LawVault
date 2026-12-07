// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dossier_manifest_file.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$DossierManifestFileCWProxy {
  DossierManifestFile manifest(DossierManifest manifest);

  DossierManifestFile signature(DossierManifestFileSignature signature);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `DossierManifestFile(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// DossierManifestFile(...).copyWith(id: 12, name: "My name")
  /// ````
  DossierManifestFile call({
    DossierManifest manifest,
    DossierManifestFileSignature signature,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfDossierManifestFile.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfDossierManifestFile.copyWith.fieldName(...)`
class _$DossierManifestFileCWProxyImpl implements _$DossierManifestFileCWProxy {
  const _$DossierManifestFileCWProxyImpl(this._value);

  final DossierManifestFile _value;

  @override
  DossierManifestFile manifest(DossierManifest manifest) =>
      this(manifest: manifest);

  @override
  DossierManifestFile signature(DossierManifestFileSignature signature) =>
      this(signature: signature);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `DossierManifestFile(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// DossierManifestFile(...).copyWith(id: 12, name: "My name")
  /// ````
  DossierManifestFile call({
    Object? manifest = const $CopyWithPlaceholder(),
    Object? signature = const $CopyWithPlaceholder(),
  }) {
    return DossierManifestFile(
      manifest: manifest == const $CopyWithPlaceholder()
          ? _value.manifest
          // ignore: cast_nullable_to_non_nullable
          : manifest as DossierManifest,
      signature: signature == const $CopyWithPlaceholder()
          ? _value.signature
          // ignore: cast_nullable_to_non_nullable
          : signature as DossierManifestFileSignature,
    );
  }
}

extension $DossierManifestFileCopyWith on DossierManifestFile {
  /// Returns a callable class that can be used as follows: `instanceOfDossierManifestFile.copyWith(...)` or like so:`instanceOfDossierManifestFile.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$DossierManifestFileCWProxy get copyWith =>
      _$DossierManifestFileCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DossierManifestFile _$DossierManifestFileFromJson(Map<String, dynamic> json) =>
    $checkedCreate('DossierManifestFile', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['manifest', 'signature']);
      final val = DossierManifestFile(
        manifest: $checkedConvert(
          'manifest',
          (v) => DossierManifest.fromJson(v as Map<String, dynamic>),
        ),
        signature: $checkedConvert(
          'signature',
          (v) =>
              DossierManifestFileSignature.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$DossierManifestFileToJson(
  DossierManifestFile instance,
) => <String, dynamic>{
  'manifest': instance.manifest.toJson(),
  'signature': instance.signature.toJson(),
};
