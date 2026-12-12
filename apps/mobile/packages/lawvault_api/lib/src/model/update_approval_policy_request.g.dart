// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_approval_policy_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$UpdateApprovalPolicyRequestCWProxy {
  UpdateApprovalPolicyRequest requiredApprovers(int requiredApprovers);

  UpdateApprovalPolicyRequest ttlHours(int ttlHours);

  UpdateApprovalPolicyRequest reason(String reason);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `UpdateApprovalPolicyRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// UpdateApprovalPolicyRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  UpdateApprovalPolicyRequest call({
    int requiredApprovers,
    int ttlHours,
    String reason,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfUpdateApprovalPolicyRequest.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfUpdateApprovalPolicyRequest.copyWith.fieldName(...)`
class _$UpdateApprovalPolicyRequestCWProxyImpl
    implements _$UpdateApprovalPolicyRequestCWProxy {
  const _$UpdateApprovalPolicyRequestCWProxyImpl(this._value);

  final UpdateApprovalPolicyRequest _value;

  @override
  UpdateApprovalPolicyRequest requiredApprovers(int requiredApprovers) =>
      this(requiredApprovers: requiredApprovers);

  @override
  UpdateApprovalPolicyRequest ttlHours(int ttlHours) =>
      this(ttlHours: ttlHours);

  @override
  UpdateApprovalPolicyRequest reason(String reason) => this(reason: reason);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `UpdateApprovalPolicyRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// UpdateApprovalPolicyRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  UpdateApprovalPolicyRequest call({
    Object? requiredApprovers = const $CopyWithPlaceholder(),
    Object? ttlHours = const $CopyWithPlaceholder(),
    Object? reason = const $CopyWithPlaceholder(),
  }) {
    return UpdateApprovalPolicyRequest(
      requiredApprovers: requiredApprovers == const $CopyWithPlaceholder()
          ? _value.requiredApprovers
          // ignore: cast_nullable_to_non_nullable
          : requiredApprovers as int,
      ttlHours: ttlHours == const $CopyWithPlaceholder()
          ? _value.ttlHours
          // ignore: cast_nullable_to_non_nullable
          : ttlHours as int,
      reason: reason == const $CopyWithPlaceholder()
          ? _value.reason
          // ignore: cast_nullable_to_non_nullable
          : reason as String,
    );
  }
}

extension $UpdateApprovalPolicyRequestCopyWith on UpdateApprovalPolicyRequest {
  /// Returns a callable class that can be used as follows: `instanceOfUpdateApprovalPolicyRequest.copyWith(...)` or like so:`instanceOfUpdateApprovalPolicyRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$UpdateApprovalPolicyRequestCWProxy get copyWith =>
      _$UpdateApprovalPolicyRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UpdateApprovalPolicyRequest _$UpdateApprovalPolicyRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('UpdateApprovalPolicyRequest', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['requiredApprovers', 'ttlHours', 'reason'],
  );
  final val = UpdateApprovalPolicyRequest(
    requiredApprovers: $checkedConvert(
      'requiredApprovers',
      (v) => (v as num).toInt(),
    ),
    ttlHours: $checkedConvert('ttlHours', (v) => (v as num).toInt()),
    reason: $checkedConvert('reason', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$UpdateApprovalPolicyRequestToJson(
  UpdateApprovalPolicyRequest instance,
) => <String, dynamic>{
  'requiredApprovers': instance.requiredApprovers,
  'ttlHours': instance.ttlHours,
  'reason': instance.reason,
};
