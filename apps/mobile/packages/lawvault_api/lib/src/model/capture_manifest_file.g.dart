// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'capture_manifest_file.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CaptureManifestFileCWProxy {
  CaptureManifestFile sha256(String sha256);

  CaptureManifestFile sizeBytes(int sizeBytes);

  CaptureManifestFile mimeType(String mimeType);

  CaptureManifestFile originalName(String originalName);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CaptureManifestFile(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CaptureManifestFile(...).copyWith(id: 12, name: "My name")
  /// ````
  CaptureManifestFile call({
    String sha256,
    int sizeBytes,
    String mimeType,
    String originalName,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCaptureManifestFile.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCaptureManifestFile.copyWith.fieldName(...)`
class _$CaptureManifestFileCWProxyImpl implements _$CaptureManifestFileCWProxy {
  const _$CaptureManifestFileCWProxyImpl(this._value);

  final CaptureManifestFile _value;

  @override
  CaptureManifestFile sha256(String sha256) => this(sha256: sha256);

  @override
  CaptureManifestFile sizeBytes(int sizeBytes) => this(sizeBytes: sizeBytes);

  @override
  CaptureManifestFile mimeType(String mimeType) => this(mimeType: mimeType);

  @override
  CaptureManifestFile originalName(String originalName) =>
      this(originalName: originalName);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CaptureManifestFile(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CaptureManifestFile(...).copyWith(id: 12, name: "My name")
  /// ````
  CaptureManifestFile call({
    Object? sha256 = const $CopyWithPlaceholder(),
    Object? sizeBytes = const $CopyWithPlaceholder(),
    Object? mimeType = const $CopyWithPlaceholder(),
    Object? originalName = const $CopyWithPlaceholder(),
  }) {
    return CaptureManifestFile(
      sha256: sha256 == const $CopyWithPlaceholder()
          ? _value.sha256
          // ignore: cast_nullable_to_non_nullable
          : sha256 as String,
      sizeBytes: sizeBytes == const $CopyWithPlaceholder()
          ? _value.sizeBytes
          // ignore: cast_nullable_to_non_nullable
          : sizeBytes as int,
      mimeType: mimeType == const $CopyWithPlaceholder()
          ? _value.mimeType
          // ignore: cast_nullable_to_non_nullable
          : mimeType as String,
      originalName: originalName == const $CopyWithPlaceholder()
          ? _value.originalName
          // ignore: cast_nullable_to_non_nullable
          : originalName as String,
    );
  }
}

extension $CaptureManifestFileCopyWith on CaptureManifestFile {
  /// Returns a callable class that can be used as follows: `instanceOfCaptureManifestFile.copyWith(...)` or like so:`instanceOfCaptureManifestFile.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CaptureManifestFileCWProxy get copyWith =>
      _$CaptureManifestFileCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CaptureManifestFile _$CaptureManifestFileFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CaptureManifestFile', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['sha256', 'sizeBytes', 'mimeType', 'originalName'],
      );
      final val = CaptureManifestFile(
        sha256: $checkedConvert('sha256', (v) => v as String),
        sizeBytes: $checkedConvert('sizeBytes', (v) => (v as num).toInt()),
        mimeType: $checkedConvert('mimeType', (v) => v as String),
        originalName: $checkedConvert('originalName', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$CaptureManifestFileToJson(
  CaptureManifestFile instance,
) => <String, dynamic>{
  'sha256': instance.sha256,
  'sizeBytes': instance.sizeBytes,
  'mimeType': instance.mimeType,
  'originalName': instance.originalName,
};
