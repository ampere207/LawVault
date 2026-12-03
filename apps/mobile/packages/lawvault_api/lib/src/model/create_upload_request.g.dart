// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_upload_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CreateUploadRequestCWProxy {
  CreateUploadRequest filename(String filename);

  CreateUploadRequest mimeType(String mimeType);

  CreateUploadRequest sizeBytes(int sizeBytes);

  CreateUploadRequest sha256(String sha256);

  CreateUploadRequest title(String? title);

  CreateUploadRequest description(String? description);

  CreateUploadRequest sensitivity(Sensitivity? sensitivity);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CreateUploadRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CreateUploadRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  CreateUploadRequest call({
    String filename,
    String mimeType,
    int sizeBytes,
    String sha256,
    String? title,
    String? description,
    Sensitivity? sensitivity,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCreateUploadRequest.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCreateUploadRequest.copyWith.fieldName(...)`
class _$CreateUploadRequestCWProxyImpl implements _$CreateUploadRequestCWProxy {
  const _$CreateUploadRequestCWProxyImpl(this._value);

  final CreateUploadRequest _value;

  @override
  CreateUploadRequest filename(String filename) => this(filename: filename);

  @override
  CreateUploadRequest mimeType(String mimeType) => this(mimeType: mimeType);

  @override
  CreateUploadRequest sizeBytes(int sizeBytes) => this(sizeBytes: sizeBytes);

  @override
  CreateUploadRequest sha256(String sha256) => this(sha256: sha256);

  @override
  CreateUploadRequest title(String? title) => this(title: title);

  @override
  CreateUploadRequest description(String? description) =>
      this(description: description);

  @override
  CreateUploadRequest sensitivity(Sensitivity? sensitivity) =>
      this(sensitivity: sensitivity);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CreateUploadRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CreateUploadRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  CreateUploadRequest call({
    Object? filename = const $CopyWithPlaceholder(),
    Object? mimeType = const $CopyWithPlaceholder(),
    Object? sizeBytes = const $CopyWithPlaceholder(),
    Object? sha256 = const $CopyWithPlaceholder(),
    Object? title = const $CopyWithPlaceholder(),
    Object? description = const $CopyWithPlaceholder(),
    Object? sensitivity = const $CopyWithPlaceholder(),
  }) {
    return CreateUploadRequest(
      filename: filename == const $CopyWithPlaceholder()
          ? _value.filename
          // ignore: cast_nullable_to_non_nullable
          : filename as String,
      mimeType: mimeType == const $CopyWithPlaceholder()
          ? _value.mimeType
          // ignore: cast_nullable_to_non_nullable
          : mimeType as String,
      sizeBytes: sizeBytes == const $CopyWithPlaceholder()
          ? _value.sizeBytes
          // ignore: cast_nullable_to_non_nullable
          : sizeBytes as int,
      sha256: sha256 == const $CopyWithPlaceholder()
          ? _value.sha256
          // ignore: cast_nullable_to_non_nullable
          : sha256 as String,
      title: title == const $CopyWithPlaceholder()
          ? _value.title
          // ignore: cast_nullable_to_non_nullable
          : title as String?,
      description: description == const $CopyWithPlaceholder()
          ? _value.description
          // ignore: cast_nullable_to_non_nullable
          : description as String?,
      sensitivity: sensitivity == const $CopyWithPlaceholder()
          ? _value.sensitivity
          // ignore: cast_nullable_to_non_nullable
          : sensitivity as Sensitivity?,
    );
  }
}

extension $CreateUploadRequestCopyWith on CreateUploadRequest {
  /// Returns a callable class that can be used as follows: `instanceOfCreateUploadRequest.copyWith(...)` or like so:`instanceOfCreateUploadRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CreateUploadRequestCWProxy get copyWith =>
      _$CreateUploadRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreateUploadRequest _$CreateUploadRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CreateUploadRequest', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['filename', 'mimeType', 'sizeBytes', 'sha256'],
      );
      final val = CreateUploadRequest(
        filename: $checkedConvert('filename', (v) => v as String),
        mimeType: $checkedConvert('mimeType', (v) => v as String),
        sizeBytes: $checkedConvert('sizeBytes', (v) => (v as num).toInt()),
        sha256: $checkedConvert('sha256', (v) => v as String),
        title: $checkedConvert('title', (v) => v as String?),
        description: $checkedConvert('description', (v) => v as String?),
        sensitivity: $checkedConvert(
          'sensitivity',
          (v) =>
              $enumDecodeNullable(_$SensitivityEnumMap, v) ??
              Sensitivity.NORMAL,
        ),
      );
      return val;
    });

Map<String, dynamic> _$CreateUploadRequestToJson(
  CreateUploadRequest instance,
) => <String, dynamic>{
  'filename': instance.filename,
  'mimeType': instance.mimeType,
  'sizeBytes': instance.sizeBytes,
  'sha256': instance.sha256,
  'title': ?instance.title,
  'description': ?instance.description,
  'sensitivity': ?_$SensitivityEnumMap[instance.sensitivity],
};

const _$SensitivityEnumMap = {
  Sensitivity.NORMAL: 'NORMAL',
  Sensitivity.RESTRICTED: 'RESTRICTED',
  Sensitivity.SEALED: 'SEALED',
};
