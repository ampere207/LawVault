// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_user.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AuthUserCWProxy {
  AuthUser id(String id);

  AuthUser username(String username);

  AuthUser name(String name);

  AuthUser org(OrgCode org);

  AuthUser roles(List<Role> roles);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AuthUser(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AuthUser(...).copyWith(id: 12, name: "My name")
  /// ````
  AuthUser call({
    String id,
    String username,
    String name,
    OrgCode org,
    List<Role> roles,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfAuthUser.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfAuthUser.copyWith.fieldName(...)`
class _$AuthUserCWProxyImpl implements _$AuthUserCWProxy {
  const _$AuthUserCWProxyImpl(this._value);

  final AuthUser _value;

  @override
  AuthUser id(String id) => this(id: id);

  @override
  AuthUser username(String username) => this(username: username);

  @override
  AuthUser name(String name) => this(name: name);

  @override
  AuthUser org(OrgCode org) => this(org: org);

  @override
  AuthUser roles(List<Role> roles) => this(roles: roles);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AuthUser(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AuthUser(...).copyWith(id: 12, name: "My name")
  /// ````
  AuthUser call({
    Object? id = const $CopyWithPlaceholder(),
    Object? username = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? org = const $CopyWithPlaceholder(),
    Object? roles = const $CopyWithPlaceholder(),
  }) {
    return AuthUser(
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

extension $AuthUserCopyWith on AuthUser {
  /// Returns a callable class that can be used as follows: `instanceOfAuthUser.copyWith(...)` or like so:`instanceOfAuthUser.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AuthUserCWProxy get copyWith => _$AuthUserCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AuthUser _$AuthUserFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AuthUser', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['id', 'username', 'name', 'org', 'roles'],
      );
      final val = AuthUser(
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

Map<String, dynamic> _$AuthUserToJson(AuthUser instance) => <String, dynamic>{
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
