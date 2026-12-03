// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'upload_session.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$UploadSessionCWProxy {
  UploadSession id(String id);

  UploadSession caseId(String caseId);

  UploadSession uploadUrl(String uploadUrl);

  UploadSession state(UploadState state);

  UploadSession offset(int offset);

  UploadSession sizeBytes(int sizeBytes);

  UploadSession evidenceId(String? evidenceId);

  UploadSession failureCode(String? failureCode);

  UploadSession expiresAt(DateTime expiresAt);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `UploadSession(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// UploadSession(...).copyWith(id: 12, name: "My name")
  /// ````
  UploadSession call({
    String id,
    String caseId,
    String uploadUrl,
    UploadState state,
    int offset,
    int sizeBytes,
    String? evidenceId,
    String? failureCode,
    DateTime expiresAt,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfUploadSession.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfUploadSession.copyWith.fieldName(...)`
class _$UploadSessionCWProxyImpl implements _$UploadSessionCWProxy {
  const _$UploadSessionCWProxyImpl(this._value);

  final UploadSession _value;

  @override
  UploadSession id(String id) => this(id: id);

  @override
  UploadSession caseId(String caseId) => this(caseId: caseId);

  @override
  UploadSession uploadUrl(String uploadUrl) => this(uploadUrl: uploadUrl);

  @override
  UploadSession state(UploadState state) => this(state: state);

  @override
  UploadSession offset(int offset) => this(offset: offset);

  @override
  UploadSession sizeBytes(int sizeBytes) => this(sizeBytes: sizeBytes);

  @override
  UploadSession evidenceId(String? evidenceId) => this(evidenceId: evidenceId);

  @override
  UploadSession failureCode(String? failureCode) =>
      this(failureCode: failureCode);

  @override
  UploadSession expiresAt(DateTime expiresAt) => this(expiresAt: expiresAt);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `UploadSession(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// UploadSession(...).copyWith(id: 12, name: "My name")
  /// ````
  UploadSession call({
    Object? id = const $CopyWithPlaceholder(),
    Object? caseId = const $CopyWithPlaceholder(),
    Object? uploadUrl = const $CopyWithPlaceholder(),
    Object? state = const $CopyWithPlaceholder(),
    Object? offset = const $CopyWithPlaceholder(),
    Object? sizeBytes = const $CopyWithPlaceholder(),
    Object? evidenceId = const $CopyWithPlaceholder(),
    Object? failureCode = const $CopyWithPlaceholder(),
    Object? expiresAt = const $CopyWithPlaceholder(),
  }) {
    return UploadSession(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      caseId: caseId == const $CopyWithPlaceholder()
          ? _value.caseId
          // ignore: cast_nullable_to_non_nullable
          : caseId as String,
      uploadUrl: uploadUrl == const $CopyWithPlaceholder()
          ? _value.uploadUrl
          // ignore: cast_nullable_to_non_nullable
          : uploadUrl as String,
      state: state == const $CopyWithPlaceholder()
          ? _value.state
          // ignore: cast_nullable_to_non_nullable
          : state as UploadState,
      offset: offset == const $CopyWithPlaceholder()
          ? _value.offset
          // ignore: cast_nullable_to_non_nullable
          : offset as int,
      sizeBytes: sizeBytes == const $CopyWithPlaceholder()
          ? _value.sizeBytes
          // ignore: cast_nullable_to_non_nullable
          : sizeBytes as int,
      evidenceId: evidenceId == const $CopyWithPlaceholder()
          ? _value.evidenceId
          // ignore: cast_nullable_to_non_nullable
          : evidenceId as String?,
      failureCode: failureCode == const $CopyWithPlaceholder()
          ? _value.failureCode
          // ignore: cast_nullable_to_non_nullable
          : failureCode as String?,
      expiresAt: expiresAt == const $CopyWithPlaceholder()
          ? _value.expiresAt
          // ignore: cast_nullable_to_non_nullable
          : expiresAt as DateTime,
    );
  }
}

extension $UploadSessionCopyWith on UploadSession {
  /// Returns a callable class that can be used as follows: `instanceOfUploadSession.copyWith(...)` or like so:`instanceOfUploadSession.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$UploadSessionCWProxy get copyWith => _$UploadSessionCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UploadSession _$UploadSessionFromJson(Map<String, dynamic> json) =>
    $checkedCreate('UploadSession', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'caseId',
          'uploadUrl',
          'state',
          'offset',
          'sizeBytes',
          'evidenceId',
          'failureCode',
          'expiresAt',
        ],
      );
      final val = UploadSession(
        id: $checkedConvert('id', (v) => v as String),
        caseId: $checkedConvert('caseId', (v) => v as String),
        uploadUrl: $checkedConvert('uploadUrl', (v) => v as String),
        state: $checkedConvert(
          'state',
          (v) => $enumDecode(_$UploadStateEnumMap, v),
        ),
        offset: $checkedConvert('offset', (v) => (v as num).toInt()),
        sizeBytes: $checkedConvert('sizeBytes', (v) => (v as num).toInt()),
        evidenceId: $checkedConvert('evidenceId', (v) => v as String?),
        failureCode: $checkedConvert('failureCode', (v) => v as String?),
        expiresAt: $checkedConvert(
          'expiresAt',
          (v) => DateTime.parse(v as String),
        ),
      );
      return val;
    });

Map<String, dynamic> _$UploadSessionToJson(UploadSession instance) =>
    <String, dynamic>{
      'id': instance.id,
      'caseId': instance.caseId,
      'uploadUrl': instance.uploadUrl,
      'state': _$UploadStateEnumMap[instance.state]!,
      'offset': instance.offset,
      'sizeBytes': instance.sizeBytes,
      'evidenceId': instance.evidenceId,
      'failureCode': instance.failureCode,
      'expiresAt': instance.expiresAt.toIso8601String(),
    };

const _$UploadStateEnumMap = {
  UploadState.RECEIVING: 'RECEIVING',
  UploadState.FINALIZING: 'FINALIZING',
  UploadState.DONE: 'DONE',
  UploadState.FAILED: 'FAILED',
};
