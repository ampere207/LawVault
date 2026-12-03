// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'capture_created.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CaptureCreatedCWProxy {
  CaptureCreated captureId(String captureId);

  CaptureCreated manifestSha256(String manifestSha256);

  CaptureCreated upload(UploadSession upload);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CaptureCreated(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CaptureCreated(...).copyWith(id: 12, name: "My name")
  /// ````
  CaptureCreated call({
    String captureId,
    String manifestSha256,
    UploadSession upload,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCaptureCreated.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCaptureCreated.copyWith.fieldName(...)`
class _$CaptureCreatedCWProxyImpl implements _$CaptureCreatedCWProxy {
  const _$CaptureCreatedCWProxyImpl(this._value);

  final CaptureCreated _value;

  @override
  CaptureCreated captureId(String captureId) => this(captureId: captureId);

  @override
  CaptureCreated manifestSha256(String manifestSha256) =>
      this(manifestSha256: manifestSha256);

  @override
  CaptureCreated upload(UploadSession upload) => this(upload: upload);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CaptureCreated(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CaptureCreated(...).copyWith(id: 12, name: "My name")
  /// ````
  CaptureCreated call({
    Object? captureId = const $CopyWithPlaceholder(),
    Object? manifestSha256 = const $CopyWithPlaceholder(),
    Object? upload = const $CopyWithPlaceholder(),
  }) {
    return CaptureCreated(
      captureId: captureId == const $CopyWithPlaceholder()
          ? _value.captureId
          // ignore: cast_nullable_to_non_nullable
          : captureId as String,
      manifestSha256: manifestSha256 == const $CopyWithPlaceholder()
          ? _value.manifestSha256
          // ignore: cast_nullable_to_non_nullable
          : manifestSha256 as String,
      upload: upload == const $CopyWithPlaceholder()
          ? _value.upload
          // ignore: cast_nullable_to_non_nullable
          : upload as UploadSession,
    );
  }
}

extension $CaptureCreatedCopyWith on CaptureCreated {
  /// Returns a callable class that can be used as follows: `instanceOfCaptureCreated.copyWith(...)` or like so:`instanceOfCaptureCreated.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CaptureCreatedCWProxy get copyWith => _$CaptureCreatedCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CaptureCreated _$CaptureCreatedFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CaptureCreated', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['captureId', 'manifestSha256', 'upload'],
      );
      final val = CaptureCreated(
        captureId: $checkedConvert('captureId', (v) => v as String),
        manifestSha256: $checkedConvert('manifestSha256', (v) => v as String),
        upload: $checkedConvert(
          'upload',
          (v) => UploadSession.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$CaptureCreatedToJson(CaptureCreated instance) =>
    <String, dynamic>{
      'captureId': instance.captureId,
      'manifestSha256': instance.manifestSha256,
      'upload': instance.upload.toJson(),
    };
