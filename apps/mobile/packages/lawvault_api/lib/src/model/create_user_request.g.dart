// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_user_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CreateUserRequestCWProxy {
  CreateUserRequest username(String username);

  CreateUserRequest name(String name);

  CreateUserRequest email(String email);

  CreateUserRequest org(OrgCode org);

  CreateUserRequest roles(List<Role> roles);

  CreateUserRequest password(String password);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CreateUserRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CreateUserRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  CreateUserRequest call({
    String username,
    String name,
    String email,
    OrgCode org,
    List<Role> roles,
    String password,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCreateUserRequest.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCreateUserRequest.copyWith.fieldName(...)`
class _$CreateUserRequestCWProxyImpl implements _$CreateUserRequestCWProxy {
  const _$CreateUserRequestCWProxyImpl(this._value);

  final CreateUserRequest _value;

  @override
  CreateUserRequest username(String username) => this(username: username);

  @override
  CreateUserRequest name(String name) => this(name: name);

  @override
  CreateUserRequest email(String email) => this(email: email);

  @override
  CreateUserRequest org(OrgCode org) => this(org: org);

  @override
  CreateUserRequest roles(List<Role> roles) => this(roles: roles);

  @override
  CreateUserRequest password(String password) => this(password: password);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CreateUserRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CreateUserRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  CreateUserRequest call({
    Object? username = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? email = const $CopyWithPlaceholder(),
    Object? org = const $CopyWithPlaceholder(),
    Object? roles = const $CopyWithPlaceholder(),
    Object? password = const $CopyWithPlaceholder(),
  }) {
    return CreateUserRequest(
      username: username == const $CopyWithPlaceholder()
          ? _value.username
          // ignore: cast_nullable_to_non_nullable
          : username as String,
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
      email: email == const $CopyWithPlaceholder()
          ? _value.email
          // ignore: cast_nullable_to_non_nullable
          : email as String,
      org: org == const $CopyWithPlaceholder()
          ? _value.org
          // ignore: cast_nullable_to_non_nullable
          : org as OrgCode,
      roles: roles == const $CopyWithPlaceholder()
          ? _value.roles
          // ignore: cast_nullable_to_non_nullable
          : roles as List<Role>,
      password: password == const $CopyWithPlaceholder()
          ? _value.password
          // ignore: cast_nullable_to_non_nullable
          : password as String,
    );
  }
}

extension $CreateUserRequestCopyWith on CreateUserRequest {
  /// Returns a callable class that can be used as follows: `instanceOfCreateUserRequest.copyWith(...)` or like so:`instanceOfCreateUserRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CreateUserRequestCWProxy get copyWith =>
      _$CreateUserRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreateUserRequest _$CreateUserRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CreateUserRequest', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'username',
          'name',
          'email',
          'org',
          'roles',
          'password',
        ],
      );
      final val = CreateUserRequest(
        username: $checkedConvert('username', (v) => v as String),
        name: $checkedConvert('name', (v) => v as String),
        email: $checkedConvert('email', (v) => v as String),
        org: $checkedConvert('org', (v) => $enumDecode(_$OrgCodeEnumMap, v)),
        roles: $checkedConvert(
          'roles',
          (v) => (v as List<dynamic>)
              .map((e) => $enumDecode(_$RoleEnumMap, e))
              .toList(),
        ),
        password: $checkedConvert('password', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$CreateUserRequestToJson(CreateUserRequest instance) =>
    <String, dynamic>{
      'username': instance.username,
      'name': instance.name,
      'email': instance.email,
      'org': _$OrgCodeEnumMap[instance.org]!,
      'roles': instance.roles.map((e) => _$RoleEnumMap[e]!).toList(),
      'password': instance.password,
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
