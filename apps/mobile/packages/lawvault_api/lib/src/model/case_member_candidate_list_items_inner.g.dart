// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'case_member_candidate_list_items_inner.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CaseMemberCandidateListItemsInnerCWProxy {
  CaseMemberCandidateListItemsInner id(String id);

  CaseMemberCandidateListItemsInner username(String username);

  CaseMemberCandidateListItemsInner name(String name);

  CaseMemberCandidateListItemsInner org(OrgCode org);

  CaseMemberCandidateListItemsInner roles(List<Role> roles);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CaseMemberCandidateListItemsInner(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CaseMemberCandidateListItemsInner(...).copyWith(id: 12, name: "My name")
  /// ````
  CaseMemberCandidateListItemsInner call({
    String id,
    String username,
    String name,
    OrgCode org,
    List<Role> roles,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCaseMemberCandidateListItemsInner.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCaseMemberCandidateListItemsInner.copyWith.fieldName(...)`
class _$CaseMemberCandidateListItemsInnerCWProxyImpl
    implements _$CaseMemberCandidateListItemsInnerCWProxy {
  const _$CaseMemberCandidateListItemsInnerCWProxyImpl(this._value);

  final CaseMemberCandidateListItemsInner _value;

  @override
  CaseMemberCandidateListItemsInner id(String id) => this(id: id);

  @override
  CaseMemberCandidateListItemsInner username(String username) =>
      this(username: username);

  @override
  CaseMemberCandidateListItemsInner name(String name) => this(name: name);

  @override
  CaseMemberCandidateListItemsInner org(OrgCode org) => this(org: org);

  @override
  CaseMemberCandidateListItemsInner roles(List<Role> roles) =>
      this(roles: roles);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CaseMemberCandidateListItemsInner(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CaseMemberCandidateListItemsInner(...).copyWith(id: 12, name: "My name")
  /// ````
  CaseMemberCandidateListItemsInner call({
    Object? id = const $CopyWithPlaceholder(),
    Object? username = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? org = const $CopyWithPlaceholder(),
    Object? roles = const $CopyWithPlaceholder(),
  }) {
    return CaseMemberCandidateListItemsInner(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      username: username == const $CopyWithPlaceholder()
          ? _value.username
          // ignore: cast_nullable_to_non_nullable
          : username as String,
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
      org: org == const $CopyWithPlaceholder()
          ? _value.org
          // ignore: cast_nullable_to_non_nullable
          : org as OrgCode,
      roles: roles == const $CopyWithPlaceholder()
          ? _value.roles
          // ignore: cast_nullable_to_non_nullable
          : roles as List<Role>,
    );
  }
}

extension $CaseMemberCandidateListItemsInnerCopyWith
    on CaseMemberCandidateListItemsInner {
  /// Returns a callable class that can be used as follows: `instanceOfCaseMemberCandidateListItemsInner.copyWith(...)` or like so:`instanceOfCaseMemberCandidateListItemsInner.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CaseMemberCandidateListItemsInnerCWProxy get copyWith =>
      _$CaseMemberCandidateListItemsInnerCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CaseMemberCandidateListItemsInner _$CaseMemberCandidateListItemsInnerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CaseMemberCandidateListItemsInner', json, (
  $checkedConvert,
) {
  $checkKeys(
    json,
    requiredKeys: const ['id', 'username', 'name', 'org', 'roles'],
  );
  final val = CaseMemberCandidateListItemsInner(
    id: $checkedConvert('id', (v) => v as String),
    username: $checkedConvert('username', (v) => v as String),
    name: $checkedConvert('name', (v) => v as String),
    org: $checkedConvert('org', (v) => $enumDecode(_$OrgCodeEnumMap, v)),
    roles: $checkedConvert(
      'roles',
      (v) => (v as List<dynamic>)
          .map((e) => $enumDecode(_$RoleEnumMap, e))
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$CaseMemberCandidateListItemsInnerToJson(
  CaseMemberCandidateListItemsInner instance,
) => <String, dynamic>{
  'id': instance.id,
  'username': instance.username,
  'name': instance.name,
  'org': _$OrgCodeEnumMap[instance.org]!,
  'roles': instance.roles.map((e) => _$RoleEnumMap[e]!).toList(),
};

const _$OrgCodeEnumMap = {
  OrgCode.POLICE: 'POLICE',
  OrgCode.FSL: 'FSL',
  OrgCode.COURT: 'COURT',
};

const _$RoleEnumMap = {
  Role.FIELD_OFFICER: 'FIELD_OFFICER',
  Role.INVESTIGATOR: 'INVESTIGATOR',
  Role.FORENSIC_ANALYST: 'FORENSIC_ANALYST',
  Role.SUPERVISOR: 'SUPERVISOR',
  Role.LEGAL_REVIEWER: 'LEGAL_REVIEWER',
  Role.SYSTEM_ADMIN: 'SYSTEM_ADMIN',
};
