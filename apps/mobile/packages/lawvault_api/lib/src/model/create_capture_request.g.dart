// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_capture_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CreateCaptureRequestCWProxy {
  CreateCaptureRequest captureId(String captureId);

  CreateCaptureRequest deviceId(String deviceId);

  CreateCaptureRequest manifest(CaptureManifest manifest);

  CreateCaptureRequest manifestSignature(String manifestSignature);

  CreateCaptureRequest caseId(String caseId);

  CreateCaptureRequest taskId(String? taskId);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CreateCaptureRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CreateCaptureRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  CreateCaptureRequest call({
    String captureId,
    String deviceId,
    CaptureManifest manifest,
    String manifestSignature,
    String caseId,
    String? taskId,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCreateCaptureRequest.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCreateCaptureRequest.copyWith.fieldName(...)`
class _$CreateCaptureRequestCWProxyImpl
    implements _$CreateCaptureRequestCWProxy {
  const _$CreateCaptureRequestCWProxyImpl(this._value);

  final CreateCaptureRequest _value;

  @override
  CreateCaptureRequest captureId(String captureId) =>
      this(captureId: captureId);

  @override
  CreateCaptureRequest deviceId(String deviceId) => this(deviceId: deviceId);

  @override
  CreateCaptureRequest manifest(CaptureManifest manifest) =>
      this(manifest: manifest);

  @override
  CreateCaptureRequest manifestSignature(String manifestSignature) =>
      this(manifestSignature: manifestSignature);

  @override
  CreateCaptureRequest caseId(String caseId) => this(caseId: caseId);

  @override
  CreateCaptureRequest taskId(String? taskId) => this(taskId: taskId);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CreateCaptureRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CreateCaptureRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  CreateCaptureRequest call({
    Object? captureId = const $CopyWithPlaceholder(),
    Object? deviceId = const $CopyWithPlaceholder(),
    Object? manifest = const $CopyWithPlaceholder(),
    Object? manifestSignature = const $CopyWithPlaceholder(),
    Object? caseId = const $CopyWithPlaceholder(),
    Object? taskId = const $CopyWithPlaceholder(),
  }) {
    return CreateCaptureRequest(
      captureId: captureId == const $CopyWithPlaceholder()
          ? _value.captureId
          // ignore: cast_nullable_to_non_nullable
          : captureId as String,
      deviceId: deviceId == const $CopyWithPlaceholder()
          ? _value.deviceId
          // ignore: cast_nullable_to_non_nullable
          : deviceId as String,
      manifest: manifest == const $CopyWithPlaceholder()
          ? _value.manifest
          // ignore: cast_nullable_to_non_nullable
          : manifest as CaptureManifest,
      manifestSignature: manifestSignature == const $CopyWithPlaceholder()
          ? _value.manifestSignature
          // ignore: cast_nullable_to_non_nullable
          : manifestSignature as String,
      caseId: caseId == const $CopyWithPlaceholder()
          ? _value.caseId
          // ignore: cast_nullable_to_non_nullable
          : caseId as String,
      taskId: taskId == const $CopyWithPlaceholder()
          ? _value.taskId
          // ignore: cast_nullable_to_non_nullable
          : taskId as String?,
    );
  }
}

extension $CreateCaptureRequestCopyWith on CreateCaptureRequest {
  /// Returns a callable class that can be used as follows: `instanceOfCreateCaptureRequest.copyWith(...)` or like so:`instanceOfCreateCaptureRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CreateCaptureRequestCWProxy get copyWith =>
      _$CreateCaptureRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreateCaptureRequest _$CreateCaptureRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CreateCaptureRequest', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'captureId',
      'deviceId',
      'manifest',
      'manifestSignature',
      'caseId',
    ],
  );
  final val = CreateCaptureRequest(
    captureId: $checkedConvert('captureId', (v) => v as String),
    deviceId: $checkedConvert('deviceId', (v) => v as String),
    manifest: $checkedConvert(
      'manifest',
      (v) => CaptureManifest.fromJson(v as Map<String, dynamic>),
    ),
    manifestSignature: $checkedConvert('manifestSignature', (v) => v as String),
    caseId: $checkedConvert('caseId', (v) => v as String),
    taskId: $checkedConvert('taskId', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$CreateCaptureRequestToJson(
  CreateCaptureRequest instance,
) => <String, dynamic>{
  'captureId': instance.captureId,
  'deviceId': instance.deviceId,
  'manifest': instance.manifest.toJson(),
  'manifestSignature': instance.manifestSignature,
  'caseId': instance.caseId,
  'taskId': ?instance.taskId,
};
