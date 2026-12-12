// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'evidence_detail.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$EvidenceDetailCWProxy {
  EvidenceDetail id(String id);

  EvidenceDetail code(String code);

  EvidenceDetail caseId(String caseId);

  EvidenceDetail title(String title);

  EvidenceDetail mediaType(MediaType mediaType);

  EvidenceDetail mimeType(String mimeType);

  EvidenceDetail sizeBytes(int sizeBytes);

  EvidenceDetail sha256(String sha256);

  EvidenceDetail originalFilename(String originalFilename);

  EvidenceDetail sensitivity(Sensitivity sensitivity);

  EvidenceDetail status(EvidenceStatus status);

  EvidenceDetail integrity(IntegrityState integrity);

  EvidenceDetail lastVerifiedAt(DateTime? lastVerifiedAt);

  EvidenceDetail source_(EvidenceSource source_);

  EvidenceDetail onLedger(bool onLedger);

  EvidenceDetail holderOrg(OrgCode? holderOrg);

  EvidenceDetail uploadedBy(PersonRef uploadedBy);

  EvidenceDetail createdAt(DateTime createdAt);

  EvidenceDetail description(String? description);

  EvidenceDetail caseCode(String caseCode);

  EvidenceDetail caseStatus(CaseStatus caseStatus);

  EvidenceDetail metadata(EvidenceDetailMetadata metadata);

  EvidenceDetail storage(List<StorageCopy> storage);

  EvidenceDetail recentChecks(List<IntegrityCheck> recentChecks);

  EvidenceDetail malwareScan(MalwareScan? malwareScan);

  EvidenceDetail can(EvidenceDetailCan can);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `EvidenceDetail(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// EvidenceDetail(...).copyWith(id: 12, name: "My name")
  /// ````
  EvidenceDetail call({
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
    String? description,
    String caseCode,
    CaseStatus caseStatus,
    EvidenceDetailMetadata metadata,
    List<StorageCopy> storage,
    List<IntegrityCheck> recentChecks,
    MalwareScan? malwareScan,
    EvidenceDetailCan can,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfEvidenceDetail.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfEvidenceDetail.copyWith.fieldName(...)`
class _$EvidenceDetailCWProxyImpl implements _$EvidenceDetailCWProxy {
  const _$EvidenceDetailCWProxyImpl(this._value);

  final EvidenceDetail _value;

  @override
  EvidenceDetail id(String id) => this(id: id);

  @override
  EvidenceDetail code(String code) => this(code: code);

  @override
  EvidenceDetail caseId(String caseId) => this(caseId: caseId);

  @override
  EvidenceDetail title(String title) => this(title: title);

  @override
  EvidenceDetail mediaType(MediaType mediaType) => this(mediaType: mediaType);

  @override
  EvidenceDetail mimeType(String mimeType) => this(mimeType: mimeType);

  @override
  EvidenceDetail sizeBytes(int sizeBytes) => this(sizeBytes: sizeBytes);

  @override
  EvidenceDetail sha256(String sha256) => this(sha256: sha256);

  @override
  EvidenceDetail originalFilename(String originalFilename) =>
      this(originalFilename: originalFilename);

  @override
  EvidenceDetail sensitivity(Sensitivity sensitivity) =>
      this(sensitivity: sensitivity);

  @override
  EvidenceDetail status(EvidenceStatus status) => this(status: status);

  @override
  EvidenceDetail integrity(IntegrityState integrity) =>
      this(integrity: integrity);

  @override
  EvidenceDetail lastVerifiedAt(DateTime? lastVerifiedAt) =>
      this(lastVerifiedAt: lastVerifiedAt);

  @override
  EvidenceDetail source_(EvidenceSource source_) => this(source_: source_);

  @override
  EvidenceDetail onLedger(bool onLedger) => this(onLedger: onLedger);

  @override
  EvidenceDetail holderOrg(OrgCode? holderOrg) => this(holderOrg: holderOrg);

  @override
  EvidenceDetail uploadedBy(PersonRef uploadedBy) =>
      this(uploadedBy: uploadedBy);

  @override
  EvidenceDetail createdAt(DateTime createdAt) => this(createdAt: createdAt);

  @override
  EvidenceDetail description(String? description) =>
      this(description: description);

  @override
  EvidenceDetail caseCode(String caseCode) => this(caseCode: caseCode);

  @override
  EvidenceDetail caseStatus(CaseStatus caseStatus) =>
      this(caseStatus: caseStatus);

  @override
  EvidenceDetail metadata(EvidenceDetailMetadata metadata) =>
      this(metadata: metadata);

  @override
  EvidenceDetail storage(List<StorageCopy> storage) => this(storage: storage);

  @override
  EvidenceDetail recentChecks(List<IntegrityCheck> recentChecks) =>
      this(recentChecks: recentChecks);

  @override
  EvidenceDetail malwareScan(MalwareScan? malwareScan) =>
      this(malwareScan: malwareScan);

  @override
  EvidenceDetail can(EvidenceDetailCan can) => this(can: can);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `EvidenceDetail(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// EvidenceDetail(...).copyWith(id: 12, name: "My name")
  /// ````
  EvidenceDetail call({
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
    Object? description = const $CopyWithPlaceholder(),
    Object? caseCode = const $CopyWithPlaceholder(),
    Object? caseStatus = const $CopyWithPlaceholder(),
    Object? metadata = const $CopyWithPlaceholder(),
    Object? storage = const $CopyWithPlaceholder(),
    Object? recentChecks = const $CopyWithPlaceholder(),
    Object? malwareScan = const $CopyWithPlaceholder(),
    Object? can = const $CopyWithPlaceholder(),
  }) {
    return EvidenceDetail(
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
      description: description == const $CopyWithPlaceholder()
          ? _value.description
          // ignore: cast_nullable_to_non_nullable
          : description as String?,
      caseCode: caseCode == const $CopyWithPlaceholder()
          ? _value.caseCode
          // ignore: cast_nullable_to_non_nullable
          : caseCode as String,
      caseStatus: caseStatus == const $CopyWithPlaceholder()
          ? _value.caseStatus
          // ignore: cast_nullable_to_non_nullable
          : caseStatus as CaseStatus,
      metadata: metadata == const $CopyWithPlaceholder()
          ? _value.metadata
          // ignore: cast_nullable_to_non_nullable
          : metadata as EvidenceDetailMetadata,
      storage: storage == const $CopyWithPlaceholder()
          ? _value.storage
          // ignore: cast_nullable_to_non_nullable
          : storage as List<StorageCopy>,
      recentChecks: recentChecks == const $CopyWithPlaceholder()
          ? _value.recentChecks
          // ignore: cast_nullable_to_non_nullable
          : recentChecks as List<IntegrityCheck>,
      malwareScan: malwareScan == const $CopyWithPlaceholder()
          ? _value.malwareScan
          // ignore: cast_nullable_to_non_nullable
          : malwareScan as MalwareScan?,
      can: can == const $CopyWithPlaceholder()
          ? _value.can
          // ignore: cast_nullable_to_non_nullable
          : can as EvidenceDetailCan,
    );
  }
}

extension $EvidenceDetailCopyWith on EvidenceDetail {
  /// Returns a callable class that can be used as follows: `instanceOfEvidenceDetail.copyWith(...)` or like so:`instanceOfEvidenceDetail.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$EvidenceDetailCWProxy get copyWith => _$EvidenceDetailCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EvidenceDetail _$EvidenceDetailFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('EvidenceDetail', json, ($checkedConvert) {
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
      'description',
      'caseCode',
      'caseStatus',
      'metadata',
      'storage',
      'recentChecks',
      'malwareScan',
      'can',
    ],
  );
  final val = EvidenceDetail(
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
    description: $checkedConvert('description', (v) => v as String?),
    caseCode: $checkedConvert('caseCode', (v) => v as String),
    caseStatus: $checkedConvert(
      'caseStatus',
      (v) => $enumDecode(_$CaseStatusEnumMap, v),
    ),
    metadata: $checkedConvert(
      'metadata',
      (v) => EvidenceDetailMetadata.fromJson(v as Map<String, dynamic>),
    ),
    storage: $checkedConvert(
      'storage',
      (v) => (v as List<dynamic>)
          .map((e) => StorageCopy.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
    recentChecks: $checkedConvert(
      'recentChecks',
      (v) => (v as List<dynamic>)
          .map((e) => IntegrityCheck.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
    malwareScan: $checkedConvert(
      'malwareScan',
      (v) => v == null ? null : MalwareScan.fromJson(v as Map<String, dynamic>),
    ),
    can: $checkedConvert(
      'can',
      (v) => EvidenceDetailCan.fromJson(v as Map<String, dynamic>),
    ),
  );
  return val;
}, fieldKeyMap: const {'source_': 'source'});

Map<String, dynamic> _$EvidenceDetailToJson(EvidenceDetail instance) =>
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
      'description': instance.description,
      'caseCode': instance.caseCode,
      'caseStatus': _$CaseStatusEnumMap[instance.caseStatus]!,
      'metadata': instance.metadata.toJson(),
      'storage': instance.storage.map((e) => e.toJson()).toList(),
      'recentChecks': instance.recentChecks.map((e) => e.toJson()).toList(),
      'malwareScan': instance.malwareScan?.toJson(),
      'can': instance.can.toJson(),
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

const _$CaseStatusEnumMap = {
  CaseStatus.OPEN: 'OPEN',
  CaseStatus.UNDER_INVESTIGATION: 'UNDER_INVESTIGATION',
  CaseStatus.CHARGESHEETED: 'CHARGESHEETED',
  CaseStatus.CLOSED: 'CLOSED',
  CaseStatus.ARCHIVED: 'ARCHIVED',
};
