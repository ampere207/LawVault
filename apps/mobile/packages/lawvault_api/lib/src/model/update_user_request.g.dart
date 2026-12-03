// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_user_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$UpdateUserRequestCWProxy {
  UpdateUserRequest roles(List<Role>? roles);

  UpdateUserRequest status(UserStatus? status);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `UpdateUserRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// UpdateUserRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  UpdateUserRequest call({List<Role>? roles, UserStatus? status});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfUpdateUserRequest.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfUpdateUserRequest.copyWith.fieldName(...)`
class _$UpdateUserRequestCWProxyImpl implements _$UpdateUserRequestCWProxy {
  const _$UpdateUserRequestCWProxyImpl(this._value);

  final UpdateUserRequest _value;

  @override
  UpdateUserRequest roles(List<Role>? roles) => this(roles: roles);

  @override
  UpdateUserRequest status(UserStatus? status) => this(status: status);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `UpdateUserRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// UpdateUserRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  UpdateUserRequest call({
    Object? roles = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
  }) {
    return UpdateUserRequest(
      roles: roles == const $CopyWithPlaceholder()
          ? _value.roles
          // ignore: cast_nullable_to_non_nullable
          : roles as List<Role>?,
      status: status == const $CopyWithPlaceholder()
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as UserStatus?,
    );
  }
}

extension $UpdateUserRequestCopyWith on UpdateUserRequest {
  /// Returns a callable class that can be used as follows: `instanceOfUpdateUserRequest.copyWith(...)` or like so:`instanceOfUpdateUserRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$UpdateUserRequestCWProxy get copyWith =>
      _$UpdateUserRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UpdateUserRequest _$UpdateUserRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('UpdateUserRequest', json, ($checkedConvert) {
      final val = UpdateUserRequest(
        roles: $checkedConvert(
          'roles',
          (v) => (v as List<dynamic>?)
              ?.map((e) => $enumDecode(_$RoleEnumMap, e))
              .toList(),
        ),
        status: $checkedConvert(
          'status',
          (v) => $enumDecodeNullable(_$UserStatusEnumMap, v),
        ),
      );
      return val;
    });

Map<String, dynamic> _$UpdateUserRequestToJson(UpdateUserRequest instance) =>
    <String, dynamic>{
      'roles': ?instance.roles?.map((e) => _$RoleEnumMap[e]!).toList(),
      'status': ?_$UserStatusEnumMap[instance.status],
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
