// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'case_summary.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CaseSummaryCWProxy {
  CaseSummary id(String id);

  CaseSummary code(String code);

  CaseSummary title(String title);

  CaseSummary status(CaseStatus status);

  CaseSummary sensitivity(Sensitivity sensitivity);

  CaseSummary org(OrgCode org);

  CaseSummary policeStation(String policeStation);

  CaseSummary firNumber(String? firNumber);

  CaseSummary offenceSections(List<String> offenceSections);

  CaseSummary lead(PersonRef lead);

  CaseSummary myRole(CaseRole? myRole);

  CaseSummary evidenceCount(int evidenceCount);

  CaseSummary createdAt(DateTime createdAt);

  CaseSummary updatedAt(DateTime updatedAt);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CaseSummary(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CaseSummary(...).copyWith(id: 12, name: "My name")
  /// ````
  CaseSummary call({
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
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCaseSummary.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCaseSummary.copyWith.fieldName(...)`
class _$CaseSummaryCWProxyImpl implements _$CaseSummaryCWProxy {
  const _$CaseSummaryCWProxyImpl(this._value);

  final CaseSummary _value;

  @override
  CaseSummary id(String id) => this(id: id);

  @override
  CaseSummary code(String code) => this(code: code);

  @override
  CaseSummary title(String title) => this(title: title);

  @override
  CaseSummary status(CaseStatus status) => this(status: status);

  @override
  CaseSummary sensitivity(Sensitivity sensitivity) =>
      this(sensitivity: sensitivity);

  @override
  CaseSummary org(OrgCode org) => this(org: org);

  @override
  CaseSummary policeStation(String policeStation) =>
      this(policeStation: policeStation);

  @override
  CaseSummary firNumber(String? firNumber) => this(firNumber: firNumber);

  @override
  CaseSummary offenceSections(List<String> offenceSections) =>
      this(offenceSections: offenceSections);

  @override
  CaseSummary lead(PersonRef lead) => this(lead: lead);

  @override
  CaseSummary myRole(CaseRole? myRole) => this(myRole: myRole);

  @override
  CaseSummary evidenceCount(int evidenceCount) =>
      this(evidenceCount: evidenceCount);

  @override
  CaseSummary createdAt(DateTime createdAt) => this(createdAt: createdAt);

  @override
  CaseSummary updatedAt(DateTime updatedAt) => this(updatedAt: updatedAt);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CaseSummary(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CaseSummary(...).copyWith(id: 12, name: "My name")
  /// ````
  CaseSummary call({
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
  }) {
    return CaseSummary(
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
    );
  }
}

extension $CaseSummaryCopyWith on CaseSummary {
  /// Returns a callable class that can be used as follows: `instanceOfCaseSummary.copyWith(...)` or like so:`instanceOfCaseSummary.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CaseSummaryCWProxy get copyWith => _$CaseSummaryCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CaseSummary _$CaseSummaryFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CaseSummary', json, ($checkedConvert) {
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
    ],
  );
  final val = CaseSummary(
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
  );
  return val;
});

Map<String, dynamic> _$CaseSummaryToJson(CaseSummary instance) =>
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
