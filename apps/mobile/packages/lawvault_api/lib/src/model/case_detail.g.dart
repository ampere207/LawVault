// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'case_detail.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CaseDetailCWProxy {
  CaseDetail id(String id);

  CaseDetail code(String code);

  CaseDetail title(String title);

  CaseDetail status(CaseStatus status);

  CaseDetail sensitivity(Sensitivity sensitivity);

  CaseDetail org(OrgCode org);

  CaseDetail policeStation(String policeStation);

  CaseDetail firNumber(String? firNumber);

  CaseDetail offenceSections(List<String> offenceSections);

  CaseDetail lead(PersonRef lead);

  CaseDetail myRole(CaseRole? myRole);

  CaseDetail evidenceCount(int evidenceCount);

  CaseDetail createdAt(DateTime createdAt);

  CaseDetail updatedAt(DateTime updatedAt);

  CaseDetail description(String? description);

  CaseDetail can(CaseDetailCan can);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CaseDetail(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CaseDetail(...).copyWith(id: 12, name: "My name")
  /// ````
  CaseDetail call({
    String id,
    String code,
    String title,
    CaseStatus status,
    Sensitivity sensitivity,
    OrgCode org,
    String policeStation,
    String? firNumber,
    List<String> offenceSections,
    PersonRef lead,
    CaseRole? myRole,
    int evidenceCount,
    DateTime createdAt,
    DateTime updatedAt,
    String? description,
    CaseDetailCan can,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCaseDetail.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCaseDetail.copyWith.fieldName(...)`
class _$CaseDetailCWProxyImpl implements _$CaseDetailCWProxy {
  const _$CaseDetailCWProxyImpl(this._value);

  final CaseDetail _value;

  @override
  CaseDetail id(String id) => this(id: id);

  @override
  CaseDetail code(String code) => this(code: code);

  @override
  CaseDetail title(String title) => this(title: title);

  @override
  CaseDetail status(CaseStatus status) => this(status: status);

  @override
  CaseDetail sensitivity(Sensitivity sensitivity) =>
      this(sensitivity: sensitivity);

  @override
  CaseDetail org(OrgCode org) => this(org: org);

  @override
  CaseDetail policeStation(String policeStation) =>
      this(policeStation: policeStation);

  @override
  CaseDetail firNumber(String? firNumber) => this(firNumber: firNumber);

  @override
  CaseDetail offenceSections(List<String> offenceSections) =>
      this(offenceSections: offenceSections);

  @override
  CaseDetail lead(PersonRef lead) => this(lead: lead);

  @override
  CaseDetail myRole(CaseRole? myRole) => this(myRole: myRole);

  @override
  CaseDetail evidenceCount(int evidenceCount) =>
      this(evidenceCount: evidenceCount);

  @override
  CaseDetail createdAt(DateTime createdAt) => this(createdAt: createdAt);

  @override
  CaseDetail updatedAt(DateTime updatedAt) => this(updatedAt: updatedAt);

  @override
  CaseDetail description(String? description) => this(description: description);

  @override
  CaseDetail can(CaseDetailCan can) => this(can: can);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CaseDetail(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CaseDetail(...).copyWith(id: 12, name: "My name")
  /// ````
  CaseDetail call({
    Object? id = const $CopyWithPlaceholder(),
    Object? code = const $CopyWithPlaceholder(),
    Object? title = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? sensitivity = const $CopyWithPlaceholder(),
    Object? org = const $CopyWithPlaceholder(),
    Object? policeStation = const $CopyWithPlaceholder(),
    Object? firNumber = const $CopyWithPlaceholder(),
    Object? offenceSections = const $CopyWithPlaceholder(),
    Object? lead = const $CopyWithPlaceholder(),
    Object? myRole = const $CopyWithPlaceholder(),
    Object? evidenceCount = const $CopyWithPlaceholder(),
    Object? createdAt = const $CopyWithPlaceholder(),
    Object? updatedAt = const $CopyWithPlaceholder(),
    Object? description = const $CopyWithPlaceholder(),
    Object? can = const $CopyWithPlaceholder(),
  }) {
    return CaseDetail(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      code: code == const $CopyWithPlaceholder()
          ? _value.code
          // ignore: cast_nullable_to_non_nullable
          : code as String,
      title: title == const $CopyWithPlaceholder()
          ? _value.title
          // ignore: cast_nullable_to_non_nullable
          : title as String,
      status: status == const $CopyWithPlaceholder()
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as CaseStatus,
      sensitivity: sensitivity == const $CopyWithPlaceholder()
          ? _value.sensitivity
          // ignore: cast_nullable_to_non_nullable
          : sensitivity as Sensitivity,
      org: org == const $CopyWithPlaceholder()
          ? _value.org
          // ignore: cast_nullable_to_non_nullable
          : org as OrgCode,
      policeStation: policeStation == const $CopyWithPlaceholder()
          ? _value.policeStation
          // ignore: cast_nullable_to_non_nullable
          : policeStation as String,
      firNumber: firNumber == const $CopyWithPlaceholder()
          ? _value.firNumber
          // ignore: cast_nullable_to_non_nullable
          : firNumber as String?,
      offenceSections: offenceSections == const $CopyWithPlaceholder()
          ? _value.offenceSections
          // ignore: cast_nullable_to_non_nullable
          : offenceSections as List<String>,
      lead: lead == const $CopyWithPlaceholder()
          ? _value.lead
          // ignore: cast_nullable_to_non_nullable
          : lead as PersonRef,
      myRole: myRole == const $CopyWithPlaceholder()
          ? _value.myRole
          // ignore: cast_nullable_to_non_nullable
          : myRole as CaseRole?,
      evidenceCount: evidenceCount == const $CopyWithPlaceholder()
          ? _value.evidenceCount
          // ignore: cast_nullable_to_non_nullable
          : evidenceCount as int,
      createdAt: createdAt == const $CopyWithPlaceholder()
          ? _value.createdAt
          // ignore: cast_nullable_to_non_nullable
          : createdAt as DateTime,
      updatedAt: updatedAt == const $CopyWithPlaceholder()
          ? _value.updatedAt
          // ignore: cast_nullable_to_non_nullable
          : updatedAt as DateTime,
      description: description == const $CopyWithPlaceholder()
          ? _value.description
          // ignore: cast_nullable_to_non_nullable
          : description as String?,
      can: can == const $CopyWithPlaceholder()
          ? _value.can
          // ignore: cast_nullable_to_non_nullable
          : can as CaseDetailCan,
    );
  }
}

extension $CaseDetailCopyWith on CaseDetail {
  /// Returns a callable class that can be used as follows: `instanceOfCaseDetail.copyWith(...)` or like so:`instanceOfCaseDetail.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CaseDetailCWProxy get copyWith => _$CaseDetailCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CaseDetail _$CaseDetailFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CaseDetail', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'code',
      'title',
      'status',
      'sensitivity',
      'org',
      'policeStation',
      'firNumber',
      'offenceSections',
      'lead',
      'myRole',
      'evidenceCount',
      'createdAt',
      'updatedAt',
      'description',
      'can',
    ],
  );
  final val = CaseDetail(
    id: $checkedConvert('id', (v) => v as String),
    code: $checkedConvert('code', (v) => v as String),
    title: $checkedConvert('title', (v) => v as String),
    status: $checkedConvert(
      'status',
      (v) => $enumDecode(_$CaseStatusEnumMap, v),
    ),
    sensitivity: $checkedConvert(
      'sensitivity',
      (v) => $enumDecode(_$SensitivityEnumMap, v),
    ),
    org: $checkedConvert('org', (v) => $enumDecode(_$OrgCodeEnumMap, v)),
    policeStation: $checkedConvert('policeStation', (v) => v as String),
    firNumber: $checkedConvert('firNumber', (v) => v as String?),
    offenceSections: $checkedConvert(
      'offenceSections',
      (v) => (v as List<dynamic>).map((e) => e as String).toList(),
    ),
    lead: $checkedConvert(
      'lead',
      (v) => PersonRef.fromJson(v as Map<String, dynamic>),
    ),
    myRole: $checkedConvert(
      'myRole',
      (v) => $enumDecodeNullable(_$CaseRoleEnumMap, v),
    ),
    evidenceCount: $checkedConvert('evidenceCount', (v) => (v as num).toInt()),
    createdAt: $checkedConvert('createdAt', (v) => DateTime.parse(v as String)),
    updatedAt: $checkedConvert('updatedAt', (v) => DateTime.parse(v as String)),
    description: $checkedConvert('description', (v) => v as String?),
    can: $checkedConvert(
      'can',
      (v) => CaseDetailCan.fromJson(v as Map<String, dynamic>),
    ),
  );
  return val;
});

Map<String, dynamic> _$CaseDetailToJson(CaseDetail instance) =>
    <String, dynamic>{
      'id': instance.id,
      'code': instance.code,
      'title': instance.title,
      'status': _$CaseStatusEnumMap[instance.status]!,
      'sensitivity': _$SensitivityEnumMap[instance.sensitivity]!,
      'org': _$OrgCodeEnumMap[instance.org]!,
      'policeStation': instance.policeStation,
      'firNumber': instance.firNumber,
      'offenceSections': instance.offenceSections,
      'lead': instance.lead.toJson(),
      'myRole': _$CaseRoleEnumMap[instance.myRole],
      'evidenceCount': instance.evidenceCount,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
      'description': instance.description,
      'can': instance.can.toJson(),
    };

const _$CaseStatusEnumMap = {
  CaseStatus.OPEN: 'OPEN',
  CaseStatus.UNDER_INVESTIGATION: 'UNDER_INVESTIGATION',
  CaseStatus.CHARGESHEETED: 'CHARGESHEETED',
  CaseStatus.CLOSED: 'CLOSED',
  CaseStatus.ARCHIVED: 'ARCHIVED',
};

const _$SensitivityEnumMap = {
  Sensitivity.NORMAL: 'NORMAL',
  Sensitivity.RESTRICTED: 'RESTRICTED',
  Sensitivity.SEALED: 'SEALED',
};

const _$OrgCodeEnumMap = {
  OrgCode.POLICE: 'POLICE',
  OrgCode.FSL: 'FSL',
  OrgCode.COURT: 'COURT',
};

const _$CaseRoleEnumMap = {
  CaseRole.LEAD: 'LEAD',
  CaseRole.MEMBER: 'MEMBER',
  CaseRole.ANALYST: 'ANALYST',
  CaseRole.REVIEWER: 'REVIEWER',
};
