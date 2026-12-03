// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'capture_status.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CaptureStatusCWProxy {
  CaptureStatus captureId(String captureId);

  CaptureStatus upload(UploadSession upload);

  CaptureStatus evidenceId(String? evidenceId);

  CaptureStatus evidenceCode(String? evidenceCode);

  CaptureStatus onLedger(bool onLedger);

  CaptureStatus tsa(CaptureStatusTsa? tsa);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CaptureStatus(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CaptureStatus(...).copyWith(id: 12, name: "My name")
  /// ````
  CaptureStatus call({
    String captureId,
    UploadSession upload,
    String? evidenceId,
    String? evidenceCode,
    bool onLedger,
    CaptureStatusTsa? tsa,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCaptureStatus.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCaptureStatus.copyWith.fieldName(...)`
class _$CaptureStatusCWProxyImpl implements _$CaptureStatusCWProxy {
  const _$CaptureStatusCWProxyImpl(this._value);

  final CaptureStatus _value;

  @override
  CaptureStatus captureId(String captureId) => this(captureId: captureId);

  @override
  CaptureStatus upload(UploadSession upload) => this(upload: upload);

  @override
  CaptureStatus evidenceId(String? evidenceId) => this(evidenceId: evidenceId);

  @override
  CaptureStatus evidenceCode(String? evidenceCode) =>
      this(evidenceCode: evidenceCode);

  @override
  CaptureStatus onLedger(bool onLedger) => this(onLedger: onLedger);

  @override
  CaptureStatus tsa(CaptureStatusTsa? tsa) => this(tsa: tsa);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CaptureStatus(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CaptureStatus(...).copyWith(id: 12, name: "My name")
  /// ````
  CaptureStatus call({
    Object? captureId = const $CopyWithPlaceholder(),
    Object? upload = const $CopyWithPlaceholder(),
    Object? evidenceId = const $CopyWithPlaceholder(),
    Object? evidenceCode = const $CopyWithPlaceholder(),
    Object? onLedger = const $CopyWithPlaceholder(),
    Object? tsa = const $CopyWithPlaceholder(),
  }) {
    return CaptureStatus(
      captureId: captureId == const $CopyWithPlaceholder()
          ? _value.captureId
          // ignore: cast_nullable_to_non_nullable
          : captureId as String,
      upload: upload == const $CopyWithPlaceholder()
          ? _value.upload
          // ignore: cast_nullable_to_non_nullable
          : upload as UploadSession,
      evidenceId: evidenceId == const $CopyWithPlaceholder()
          ? _value.evidenceId
          // ignore: cast_nullable_to_non_nullable
          : evidenceId as String?,
      evidenceCode: evidenceCode == const $CopyWithPlaceholder()
          ? _value.evidenceCode
          // ignore: cast_nullable_to_non_nullable
          : evidenceCode as String?,
      onLedger: onLedger == const $CopyWithPlaceholder()
          ? _value.onLedger
          // ignore: cast_nullable_to_non_nullable
          : onLedger as bool,
      tsa: tsa == const $CopyWithPlaceholder()
          ? _value.tsa
          // ignore: cast_nullable_to_non_nullable
          : tsa as CaptureStatusTsa?,
    );
  }
}

extension $CaptureStatusCopyWith on CaptureStatus {
  /// Returns a callable class that can be used as follows: `instanceOfCaptureStatus.copyWith(...)` or like so:`instanceOfCaptureStatus.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CaptureStatusCWProxy get copyWith => _$CaptureStatusCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CaptureStatus _$CaptureStatusFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CaptureStatus', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'captureId',
          'upload',
          'evidenceId',
          'evidenceCode',
          'onLedger',
          'tsa',
        ],
      );
      final val = CaptureStatus(
        captureId: $checkedConvert('captureId', (v) => v as String),
        upload: $checkedConvert(
          'upload',
          (v) => UploadSession.fromJson(v as Map<String, dynamic>),
        ),
        evidenceId: $checkedConvert('evidenceId', (v) => v as String?),
        evidenceCode: $checkedConvert('evidenceCode', (v) => v as String?),
        onLedger: $checkedConvert('onLedger', (v) => v as bool),
        tsa: $checkedConvert(
          'tsa',
          (v) => v == null
              ? null
              : CaptureStatusTsa.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$CaptureStatusToJson(CaptureStatus instance) =>
    <String, dynamic>{
      'captureId': instance.captureId,
      'upload': instance.upload.toJson(),
      'evidenceId': instance.evidenceId,
      'evidenceCode': instance.evidenceCode,
      'onLedger': instance.onLedger,
      'tsa': instance.tsa?.toJson(),
    };
