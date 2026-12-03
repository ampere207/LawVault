// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'case_member.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CaseMemberCWProxy {
  CaseMember user(PersonRef user);

  CaseMember roles(List<Role> roles);

  CaseMember caseRole(CaseRole caseRole);

  CaseMember addedAt(DateTime addedAt);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CaseMember(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CaseMember(...).copyWith(id: 12, name: "My name")
  /// ````
  CaseMember call({
    PersonRef user,
    List<Role> roles,
    CaseRole caseRole,
    DateTime addedAt,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCaseMember.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCaseMember.copyWith.fieldName(...)`
class _$CaseMemberCWProxyImpl implements _$CaseMemberCWProxy {
  const _$CaseMemberCWProxyImpl(this._value);

  final CaseMember _value;

  @override
  CaseMember user(PersonRef user) => this(user: user);

  @override
  CaseMember roles(List<Role> roles) => this(roles: roles);

  @override
  CaseMember caseRole(CaseRole caseRole) => this(caseRole: caseRole);

  @override
  CaseMember addedAt(DateTime addedAt) => this(addedAt: addedAt);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CaseMember(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CaseMember(...).copyWith(id: 12, name: "My name")
  /// ````
  CaseMember call({
    Object? user = const $CopyWithPlaceholder(),
    Object? roles = const $CopyWithPlaceholder(),
    Object? caseRole = const $CopyWithPlaceholder(),
    Object? addedAt = const $CopyWithPlaceholder(),
  }) {
    return CaseMember(
      user: user == const $CopyWithPlaceholder()
          ? _value.user
          // ignore: cast_nullable_to_non_nullable
          : user as PersonRef,
      roles: roles == const $CopyWithPlaceholder()
          ? _value.roles
          // ignore: cast_nullable_to_non_nullable
          : roles as List<Role>,
      caseRole: caseRole == const $CopyWithPlaceholder()
          ? _value.caseRole
          // ignore: cast_nullable_to_non_nullable
          : caseRole as CaseRole,
      addedAt: addedAt == const $CopyWithPlaceholder()
          ? _value.addedAt
          // ignore: cast_nullable_to_non_nullable
          : addedAt as DateTime,
    );
  }
}

extension $CaseMemberCopyWith on CaseMember {
  /// Returns a callable class that can be used as follows: `instanceOfCaseMember.copyWith(...)` or like so:`instanceOfCaseMember.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CaseMemberCWProxy get copyWith => _$CaseMemberCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CaseMember _$CaseMemberFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CaseMember', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['user', 'roles', 'caseRole', 'addedAt'],
      );
      final val = CaseMember(
        user: $checkedConvert(
          'user',
          (v) => PersonRef.fromJson(v as Map<String, dynamic>),
        ),
        roles: $checkedConvert(
          'roles',
          (v) => (v as List<dynamic>)
              .map((e) => $enumDecode(_$RoleEnumMap, e))
              .toList(),
        ),
        caseRole: $checkedConvert(
          'caseRole',
          (v) => $enumDecode(_$CaseRoleEnumMap, v),
        ),
        addedAt: $checkedConvert('addedAt', (v) => DateTime.parse(v as String)),
      );
      return val;
    });

Map<String, dynamic> _$CaseMemberToJson(CaseMember instance) =>
    <String, dynamic>{
      'user': instance.user.toJson(),
      'roles': instance.roles.map((e) => _$RoleEnumMap[e]!).toList(),
      'caseRole': _$CaseRoleEnumMap[instance.caseRole]!,
      'addedAt': instance.addedAt.toIso8601String(),
    };

const _$RoleEnumMap = {
  Role.FIELD_OFFICER: 'FIELD_OFFICER',
  Role.INVESTIGATOR: 'INVESTIGATOR',
  Role.FORENSIC_ANALYST: 'FORENSIC_ANALYST',
  Role.SUPERVISOR: 'SUPERVISOR',
  Role.LEGAL_REVIEWER: 'LEGAL_REVIEWER',
  Role.SYSTEM_ADMIN: 'SYSTEM_ADMIN',
};

const _$CaseRoleEnumMap = {
  CaseRole.LEAD: 'LEAD',
  CaseRole.MEMBER: 'MEMBER',
  CaseRole.ANALYST: 'ANALYST',
  CaseRole.REVIEWER: 'REVIEWER',
};
