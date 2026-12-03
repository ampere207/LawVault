// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_summary.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$UserSummaryCWProxy {
  UserSummary id(String id);

  UserSummary username(String username);

  UserSummary name(String name);

  UserSummary email(String email);

  UserSummary org(OrgCode org);

  UserSummary roles(List<Role> roles);

  UserSummary status(UserStatus status);

  UserSummary mfaEnrolled(bool mfaEnrolled);

  UserSummary lastLoginAt(DateTime? lastLoginAt);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `UserSummary(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// UserSummary(...).copyWith(id: 12, name: "My name")
  /// ````
  UserSummary call({
    String id,
    String username,
    String name,
    String email,
    OrgCode org,
    List<Role> roles,
    UserStatus status,
    bool mfaEnrolled,
    DateTime? lastLoginAt,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfUserSummary.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfUserSummary.copyWith.fieldName(...)`
class _$UserSummaryCWProxyImpl implements _$UserSummaryCWProxy {
  const _$UserSummaryCWProxyImpl(this._value);

  final UserSummary _value;

  @override
  UserSummary id(String id) => this(id: id);

  @override
  UserSummary username(String username) => this(username: username);

  @override
  UserSummary name(String name) => this(name: name);

  @override
  UserSummary email(String email) => this(email: email);

  @override
  UserSummary org(OrgCode org) => this(org: org);

  @override
  UserSummary roles(List<Role> roles) => this(roles: roles);

  @override
  UserSummary status(UserStatus status) => this(status: status);

  @override
  UserSummary mfaEnrolled(bool mfaEnrolled) => this(mfaEnrolled: mfaEnrolled);

  @override
  UserSummary lastLoginAt(DateTime? lastLoginAt) =>
      this(lastLoginAt: lastLoginAt);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `UserSummary(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// UserSummary(...).copyWith(id: 12, name: "My name")
  /// ````
  UserSummary call({
    Object? id = const $CopyWithPlaceholder(),
    Object? username = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? email = const $CopyWithPlaceholder(),
    Object? org = const $CopyWithPlaceholder(),
    Object? roles = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? mfaEnrolled = const $CopyWithPlaceholder(),
    Object? lastLoginAt = const $CopyWithPlaceholder(),
  }) {
    return UserSummary(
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
      status: status == const $CopyWithPlaceholder()
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as UserStatus,
      mfaEnrolled: mfaEnrolled == const $CopyWithPlaceholder()
          ? _value.mfaEnrolled
          // ignore: cast_nullable_to_non_nullable
          : mfaEnrolled as bool,
      lastLoginAt: lastLoginAt == const $CopyWithPlaceholder()
          ? _value.lastLoginAt
          // ignore: cast_nullable_to_non_nullable
          : lastLoginAt as DateTime?,
    );
  }
}

extension $UserSummaryCopyWith on UserSummary {
  /// Returns a callable class that can be used as follows: `instanceOfUserSummary.copyWith(...)` or like so:`instanceOfUserSummary.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$UserSummaryCWProxy get copyWith => _$UserSummaryCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserSummary _$UserSummaryFromJson(Map<String, dynamic> json) =>
    $checkedCreate('UserSummary', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'username',
          'name',
          'email',
          'org',
          'roles',
          'status',
          'mfaEnrolled',
          'lastLoginAt',
        ],
      );
      final val = UserSummary(
        id: $checkedConvert('id', (v) => v as String),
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
        status: $checkedConvert(
          'status',
          (v) => $enumDecode(_$UserStatusEnumMap, v),
        ),
        mfaEnrolled: $checkedConvert('mfaEnrolled', (v) => v as bool),
        lastLoginAt: $checkedConvert(
          'lastLoginAt',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
      );
      return val;
    });

Map<String, dynamic> _$UserSummaryToJson(UserSummary instance) =>
    <String, dynamic>{
      'id': instance.id,
      'username': instance.username,
      'name': instance.name,
      'email': instance.email,
      'org': _$OrgCodeEnumMap[instance.org]!,
      'roles': instance.roles.map((e) => _$RoleEnumMap[e]!).toList(),
      'status': _$UserStatusEnumMap[instance.status]!,
      'mfaEnrolled': instance.mfaEnrolled,
      'lastLoginAt': instance.lastLoginAt?.toIso8601String(),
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

const _$UserStatusEnumMap = {
  UserStatus.ACTIVE: 'ACTIVE',
  UserStatus.SUSPENDED: 'SUSPENDED',
  UserStatus.REVOKED: 'REVOKED',
};
