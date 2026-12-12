// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'approval_policy_list.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ApprovalPolicyListCWProxy {
  ApprovalPolicyList items(List<ApprovalPolicy> items);

  ApprovalPolicyList maxApprovers(int maxApprovers);

  ApprovalPolicyList maxTtlHours(int maxTtlHours);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ApprovalPolicyList(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ApprovalPolicyList(...).copyWith(id: 12, name: "My name")
  /// ````
  ApprovalPolicyList call({
    List<ApprovalPolicy> items,
    int maxApprovers,
    int maxTtlHours,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfApprovalPolicyList.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfApprovalPolicyList.copyWith.fieldName(...)`
class _$ApprovalPolicyListCWProxyImpl implements _$ApprovalPolicyListCWProxy {
  const _$ApprovalPolicyListCWProxyImpl(this._value);

  final ApprovalPolicyList _value;

  @override
  ApprovalPolicyList items(List<ApprovalPolicy> items) => this(items: items);

  @override
  ApprovalPolicyList maxApprovers(int maxApprovers) =>
      this(maxApprovers: maxApprovers);

  @override
  ApprovalPolicyList maxTtlHours(int maxTtlHours) =>
      this(maxTtlHours: maxTtlHours);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ApprovalPolicyList(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ApprovalPolicyList(...).copyWith(id: 12, name: "My name")
  /// ````
  ApprovalPolicyList call({
    Object? items = const $CopyWithPlaceholder(),
    Object? maxApprovers = const $CopyWithPlaceholder(),
    Object? maxTtlHours = const $CopyWithPlaceholder(),
  }) {
    return ApprovalPolicyList(
      items: items == const $CopyWithPlaceholder()
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<ApprovalPolicy>,
      maxApprovers: maxApprovers == const $CopyWithPlaceholder()
          ? _value.maxApprovers
          // ignore: cast_nullable_to_non_nullable
          : maxApprovers as int,
      maxTtlHours: maxTtlHours == const $CopyWithPlaceholder()
          ? _value.maxTtlHours
          // ignore: cast_nullable_to_non_nullable
          : maxTtlHours as int,
    );
  }
}

extension $ApprovalPolicyListCopyWith on ApprovalPolicyList {
  /// Returns a callable class that can be used as follows: `instanceOfApprovalPolicyList.copyWith(...)` or like so:`instanceOfApprovalPolicyList.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ApprovalPolicyListCWProxy get copyWith =>
      _$ApprovalPolicyListCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ApprovalPolicyList _$ApprovalPolicyListFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ApprovalPolicyList', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['items', 'maxApprovers', 'maxTtlHours'],
      );
      final val = ApprovalPolicyList(
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map((e) => ApprovalPolicy.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        maxApprovers: $checkedConvert(
          'maxApprovers',
          (v) => (v as num).toInt(),
        ),
        maxTtlHours: $checkedConvert('maxTtlHours', (v) => (v as num).toInt()),
      );
      return val;
    });

Map<String, dynamic> _$ApprovalPolicyListToJson(ApprovalPolicyList instance) =>
    <String, dynamic>{
      'items': instance.items.map((e) => e.toJson()).toList(),
      'maxApprovers': instance.maxApprovers,
      'maxTtlHours': instance.maxTtlHours,
    };
