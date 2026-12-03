// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'add_case_member_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AddCaseMemberRequestCWProxy {
  AddCaseMemberRequest userId(String userId);

  AddCaseMemberRequest caseRole(AddCaseMemberRequestCaseRoleEnum caseRole);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AddCaseMemberRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AddCaseMemberRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  AddCaseMemberRequest call({
    String userId,
    AddCaseMemberRequestCaseRoleEnum caseRole,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfAddCaseMemberRequest.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfAddCaseMemberRequest.copyWith.fieldName(...)`
class _$AddCaseMemberRequestCWProxyImpl
    implements _$AddCaseMemberRequestCWProxy {
  const _$AddCaseMemberRequestCWProxyImpl(this._value);

  final AddCaseMemberRequest _value;

  @override
  AddCaseMemberRequest userId(String userId) => this(userId: userId);

  @override
  AddCaseMemberRequest caseRole(AddCaseMemberRequestCaseRoleEnum caseRole) =>
      this(caseRole: caseRole);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AddCaseMemberRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AddCaseMemberRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  AddCaseMemberRequest call({
    Object? userId = const $CopyWithPlaceholder(),
    Object? caseRole = const $CopyWithPlaceholder(),
  }) {
    return AddCaseMemberRequest(
      userId: userId == const $CopyWithPlaceholder()
          ? _value.userId
          // ignore: cast_nullable_to_non_nullable
          : userId as String,
      caseRole: caseRole == const $CopyWithPlaceholder()
          ? _value.caseRole
          // ignore: cast_nullable_to_non_nullable
          : caseRole as AddCaseMemberRequestCaseRoleEnum,
    );
  }
}

extension $AddCaseMemberRequestCopyWith on AddCaseMemberRequest {
  /// Returns a callable class that can be used as follows: `instanceOfAddCaseMemberRequest.copyWith(...)` or like so:`instanceOfAddCaseMemberRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AddCaseMemberRequestCWProxy get copyWith =>
      _$AddCaseMemberRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AddCaseMemberRequest _$AddCaseMemberRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AddCaseMemberRequest', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['userId', 'caseRole']);
  final val = AddCaseMemberRequest(
    userId: $checkedConvert('userId', (v) => v as String),
    caseRole: $checkedConvert(
      'caseRole',
      (v) => $enumDecode(_$AddCaseMemberRequestCaseRoleEnumEnumMap, v),
    ),
  );
  return val;
});

Map<String, dynamic> _$AddCaseMemberRequestToJson(
  AddCaseMemberRequest instance,
) => <String, dynamic>{
  'userId': instance.userId,
  'caseRole': _$AddCaseMemberRequestCaseRoleEnumEnumMap[instance.caseRole]!,
};

const _$AddCaseMemberRequestCaseRoleEnumEnumMap = {
  AddCaseMemberRequestCaseRoleEnum.MEMBER: 'MEMBER',
  AddCaseMemberRequestCaseRoleEnum.ANALYST: 'ANALYST',
  AddCaseMemberRequestCaseRoleEnum.REVIEWER: 'REVIEWER',
};
