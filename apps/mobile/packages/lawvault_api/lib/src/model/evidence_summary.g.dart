// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'evidence_summary.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$EvidenceSummaryCWProxy {
  EvidenceSummary id(String id);

  EvidenceSummary code(String code);

  EvidenceSummary caseId(String caseId);

  EvidenceSummary title(String title);

  EvidenceSummary mediaType(MediaType mediaType);

  EvidenceSummary mimeType(String mimeType);

  EvidenceSummary sizeBytes(int sizeBytes);

  EvidenceSummary sha256(String sha256);

  EvidenceSummary originalFilename(String originalFilename);

  EvidenceSummary sensitivity(Sensitivity sensitivity);

  EvidenceSummary status(EvidenceStatus status);

  EvidenceSummary integrity(IntegrityState integrity);

  EvidenceSummary lastVerifiedAt(DateTime? lastVerifiedAt);

  EvidenceSummary source_(EvidenceSource source_);

  EvidenceSummary onLedger(bool onLedger);

  EvidenceSummary holderOrg(OrgCode? holderOrg);

  EvidenceSummary uploadedBy(PersonRef uploadedBy);

  EvidenceSummary createdAt(DateTime createdAt);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `EvidenceSummary(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// EvidenceSummary(...).copyWith(id: 12, name: "My name")
  /// ````
  EvidenceSummary call({
    String id,
    String code,
    String caseId,
    String title,
    MediaType mediaType,
    String mimeType,
    int sizeBytes,
    String sha256,
    String originalFilename,
    Sensitivity sensitivity,
    EvidenceStatus status,
    IntegrityState integrity,
    DateTime? lastVerifiedAt,
    EvidenceSource source_,
    bool onLedger,
    OrgCode? holderOrg,
    PersonRef uploadedBy,
    DateTime createdAt,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfEvidenceSummary.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfEvidenceSummary.copyWith.fieldName(...)`
class _$EvidenceSummaryCWProxyImpl implements _$EvidenceSummaryCWProxy {
  const _$EvidenceSummaryCWProxyImpl(this._value);

  final EvidenceSummary _value;

  @override
  EvidenceSummary id(String id) => this(id: id);

  @override
  EvidenceSummary code(String code) => this(code: code);

  @override
  EvidenceSummary caseId(String caseId) => this(caseId: caseId);

  @override
  EvidenceSummary title(String title) => this(title: title);

  @override
  EvidenceSummary mediaType(MediaType mediaType) => this(mediaType: mediaType);

  @override
  EvidenceSummary mimeType(String mimeType) => this(mimeType: mimeType);

  @override
  EvidenceSummary sizeBytes(int sizeBytes) => this(sizeBytes: sizeBytes);

  @override
  EvidenceSummary sha256(String sha256) => this(sha256: sha256);

  @override
  EvidenceSummary originalFilename(String originalFilename) =>
      this(originalFilename: originalFilename);

  @override
  EvidenceSummary sensitivity(Sensitivity sensitivity) =>
      this(sensitivity: sensitivity);

  @override
  EvidenceSummary status(EvidenceStatus status) => this(status: status);

  @override
  EvidenceSummary integrity(IntegrityState integrity) =>
      this(integrity: integrity);

  @override
  EvidenceSummary lastVerifiedAt(DateTime? lastVerifiedAt) =>
      this(lastVerifiedAt: lastVerifiedAt);

  @override
  EvidenceSummary source_(EvidenceSource source_) => this(source_: source_);

  @override
  EvidenceSummary onLedger(bool onLedger) => this(onLedger: onLedger);

  @override
  EvidenceSummary holderOrg(OrgCode? holderOrg) => this(holderOrg: holderOrg);

  @override
  EvidenceSummary uploadedBy(PersonRef uploadedBy) =>
      this(uploadedBy: uploadedBy);

  @override
  EvidenceSummary createdAt(DateTime createdAt) => this(createdAt: createdAt);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `EvidenceSummary(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// EvidenceSummary(...).copyWith(id: 12, name: "My name")
  /// ````
  EvidenceSummary call({
    Object? id = const $CopyWithPlaceholder(),
    Object? code = const $CopyWithPlaceholder(),
    Object? caseId = const $CopyWithPlaceholder(),
    Object? title = const $CopyWithPlaceholder(),
    Object? mediaType = const $CopyWithPlaceholder(),
    Object? mimeType = const $CopyWithPlaceholder(),
    Object? sizeBytes = const $CopyWithPlaceholder(),
    Object? sha256 = const $CopyWithPlaceholder(),
    Object? originalFilename = const $CopyWithPlaceholder(),
    Object? sensitivity = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? integrity = const $CopyWithPlaceholder(),
    Object? lastVerifiedAt = const $CopyWithPlaceholder(),
    Object? source_ = const $CopyWithPlaceholder(),
    Object? onLedger = const $CopyWithPlaceholder(),
    Object? holderOrg = const $CopyWithPlaceholder(),
    Object? uploadedBy = const $CopyWithPlaceholder(),
    Object? createdAt = const $CopyWithPlaceholder(),
  }) {
    return EvidenceSummary(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      code: code == const $CopyWithPlaceholder()
          ? _value.code
          // ignore: cast_nullable_to_non_nullable
          : code as String,
      caseId: caseId == const $CopyWithPlaceholder()
          ? _value.caseId
          // ignore: cast_nullable_to_non_nullable
          : caseId as String,
      title: title == const $CopyWithPlaceholder()
          ? _value.title
          // ignore: cast_nullable_to_non_nullable
          : title as String,
      mediaType: mediaType == const $CopyWithPlaceholder()
          ? _value.mediaType
          // ignore: cast_nullable_to_non_nullable
          : mediaType as MediaType,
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
      originalFilename: originalFilename == const $CopyWithPlaceholder()
          ? _value.originalFilename
          // ignore: cast_nullable_to_non_nullable
          : originalFilename as String,
      sensitivity: sensitivity == const $CopyWithPlaceholder()
          ? _value.sensitivity
          // ignore: cast_nullable_to_non_nullable
          : sensitivity as Sensitivity,
      status: status == const $CopyWithPlaceholder()
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as EvidenceStatus,
      integrity: integrity == const $CopyWithPlaceholder()
          ? _value.integrity
          // ignore: cast_nullable_to_non_nullable
          : integrity as IntegrityState,
      lastVerifiedAt: lastVerifiedAt == const $CopyWithPlaceholder()
          ? _value.lastVerifiedAt
          // ignore: cast_nullable_to_non_nullable
          : lastVerifiedAt as DateTime?,
      source_: source_ == const $CopyWithPlaceholder()
          ? _value.source_
          // ignore: cast_nullable_to_non_nullable
          : source_ as EvidenceSource,
      onLedger: onLedger == const $CopyWithPlaceholder()
          ? _value.onLedger
          // ignore: cast_nullable_to_non_nullable
          : onLedger as bool,
      holderOrg: holderOrg == const $CopyWithPlaceholder()
          ? _value.holderOrg
          // ignore: cast_nullable_to_non_nullable
          : holderOrg as OrgCode?,
      uploadedBy: uploadedBy == const $CopyWithPlaceholder()
          ? _value.uploadedBy
          // ignore: cast_nullable_to_non_nullable
          : uploadedBy as PersonRef,
      createdAt: createdAt == const $CopyWithPlaceholder()
          ? _value.createdAt
          // ignore: cast_nullable_to_non_nullable
          : createdAt as DateTime,
    );
  }
}

extension $EvidenceSummaryCopyWith on EvidenceSummary {
  /// Returns a callable class that can be used as follows: `instanceOfEvidenceSummary.copyWith(...)` or like so:`instanceOfEvidenceSummary.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$EvidenceSummaryCWProxy get copyWith => _$EvidenceSummaryCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EvidenceSummary _$EvidenceSummaryFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('EvidenceSummary', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'code',
      'caseId',
      'title',
      'mediaType',
      'mimeType',
      'sizeBytes',
      'sha256',
      'originalFilename',
      'sensitivity',
      'status',
      'integrity',
      'lastVerifiedAt',
      'source',
      'onLedger',
      'holderOrg',
      'uploadedBy',
      'createdAt',
    ],
  );
  final val = EvidenceSummary(
    id: $checkedConvert('id', (v) => v as String),
    code: $checkedConvert('code', (v) => v as String),
    caseId: $checkedConvert('caseId', (v) => v as String),
    title: $checkedConvert('title', (v) => v as String),
    mediaType: $checkedConvert(
      'mediaType',
      (v) => $enumDecode(_$MediaTypeEnumMap, v),
    ),
    mimeType: $checkedConvert('mimeType', (v) => v as String),
    sizeBytes: $checkedConvert('sizeBytes', (v) => (v as num).toInt()),
    sha256: $checkedConvert('sha256', (v) => v as String),
    originalFilename: $checkedConvert('originalFilename', (v) => v as String),
    sensitivity: $checkedConvert(
      'sensitivity',
      (v) => $enumDecode(_$SensitivityEnumMap, v),
    ),
    status: $checkedConvert(
      'status',
      (v) => $enumDecode(_$EvidenceStatusEnumMap, v),
    ),
    integrity: $checkedConvert(
      'integrity',
      (v) => $enumDecode(_$IntegrityStateEnumMap, v),
    ),
    lastVerifiedAt: $checkedConvert(
      'lastVerifiedAt',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    source_: $checkedConvert(
      'source',
      (v) => $enumDecode(_$EvidenceSourceEnumMap, v),
    ),
    onLedger: $checkedConvert('onLedger', (v) => v as bool),
    holderOrg: $checkedConvert(
      'holderOrg',
      (v) => $enumDecodeNullable(_$OrgCodeEnumMap, v),
    ),
    uploadedBy: $checkedConvert(
      'uploadedBy',
      (v) => PersonRef.fromJson(v as Map<String, dynamic>),
    ),
    createdAt: $checkedConvert('createdAt', (v) => DateTime.parse(v as String)),
  );
  return val;
}, fieldKeyMap: const {'source_': 'source'});

Map<String, dynamic> _$EvidenceSummaryToJson(EvidenceSummary instance) =>
    <String, dynamic>{
      'id': instance.id,
      'code': instance.code,
      'caseId': instance.caseId,
      'title': instance.title,
      'mediaType': _$MediaTypeEnumMap[instance.mediaType]!,
      'mimeType': instance.mimeType,
      'sizeBytes': instance.sizeBytes,
      'sha256': instance.sha256,
      'originalFilename': instance.originalFilename,
      'sensitivity': _$SensitivityEnumMap[instance.sensitivity]!,
      'status': _$EvidenceStatusEnumMap[instance.status]!,
      'integrity': _$IntegrityStateEnumMap[instance.integrity]!,
      'lastVerifiedAt': instance.lastVerifiedAt?.toIso8601String(),
      'source': _$EvidenceSourceEnumMap[instance.source_]!,
      'onLedger': instance.onLedger,
      'holderOrg': _$OrgCodeEnumMap[instance.holderOrg],
      'uploadedBy': instance.uploadedBy.toJson(),
      'createdAt': instance.createdAt.toIso8601String(),
    };

const _$MediaTypeEnumMap = {
  MediaType.IMAGE: 'IMAGE',
  MediaType.VIDEO: 'VIDEO',
  MediaType.AUDIO: 'AUDIO',
  MediaType.DOCUMENT: 'DOCUMENT',
  MediaType.LOG: 'LOG',
  MediaType.IOT: 'IOT',
  MediaType.OTHER: 'OTHER',
};

const _$SensitivityEnumMap = {
  Sensitivity.NORMAL: 'NORMAL',
  Sensitivity.RESTRICTED: 'RESTRICTED',
  Sensitivity.SEALED: 'SEALED',
};

const _$EvidenceStatusEnumMap = {
  EvidenceStatus.RECEIVED: 'RECEIVED',
  EvidenceStatus.VERIFYING: 'VERIFYING',
  EvidenceStatus.REGISTERED: 'REGISTERED',
  EvidenceStatus.REJECTED: 'REJECTED',
  EvidenceStatus.IN_CUSTODY: 'IN_CUSTODY',
  EvidenceStatus.TRANSFER_PENDING: 'TRANSFER_PENDING',
  EvidenceStatus.UNDER_EXAMINATION: 'UNDER_EXAMINATION',
  EvidenceStatus.SUBMITTED_TO_COURT: 'SUBMITTED_TO_COURT',
  EvidenceStatus.DISPOSAL_PENDING: 'DISPOSAL_PENDING',
  EvidenceStatus.DISPOSED: 'DISPOSED',
};

const _$IntegrityStateEnumMap = {
  IntegrityState.VERIFIED: 'VERIFIED',
  IntegrityState.UNVERIFIED: 'UNVERIFIED',
  IntegrityState.MISMATCH: 'MISMATCH',
  IntegrityState.UNAVAILABLE: 'UNAVAILABLE',
};

const _$EvidenceSourceEnumMap = {
  EvidenceSource.DEVICE_SIGNED: 'DEVICE_SIGNED',
  EvidenceSource.WEB_UPLOAD: 'WEB_UPLOAD',
  EvidenceSource.DERIVED: 'DERIVED',
  EvidenceSource.IMPORTED: 'IMPORTED',
};

const _$OrgCodeEnumMap = {
  OrgCode.POLICE: 'POLICE',
  OrgCode.FSL: 'FSL',
  OrgCode.COURT: 'COURT',
};
