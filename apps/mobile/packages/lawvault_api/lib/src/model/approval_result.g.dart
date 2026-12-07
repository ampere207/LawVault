// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'approval_result.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ApprovalResultCWProxy {
  ApprovalResult outcome(ApprovalResultOutcomeEnum outcome);

  ApprovalResult approval(Approval? approval);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ApprovalResult(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ApprovalResult(...).copyWith(id: 12, name: "My name")
  /// ````
  ApprovalResult call({ApprovalResultOutcomeEnum outcome, Approval? approval});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfApprovalResult.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfApprovalResult.copyWith.fieldName(...)`
class _$ApprovalResultCWProxyImpl implements _$ApprovalResultCWProxy {
  const _$ApprovalResultCWProxyImpl(this._value);

  final ApprovalResult _value;

  @override
  ApprovalResult outcome(ApprovalResultOutcomeEnum outcome) =>
      this(outcome: outcome);

  @override
  ApprovalResult approval(Approval? approval) => this(approval: approval);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ApprovalResult(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ApprovalResult(...).copyWith(id: 12, name: "My name")
  /// ````
  ApprovalResult call({
    Object? outcome = const $CopyWithPlaceholder(),
    Object? approval = const $CopyWithPlaceholder(),
  }) {
    return ApprovalResult(
      outcome: outcome == const $CopyWithPlaceholder()
          ? _value.outcome
          // ignore: cast_nullable_to_non_nullable
          : outcome as ApprovalResultOutcomeEnum,
      approval: approval == const $CopyWithPlaceholder()
          ? _value.approval
          // ignore: cast_nullable_to_non_nullable
          : approval as Approval?,
    );
  }
}

extension $ApprovalResultCopyWith on ApprovalResult {
  /// Returns a callable class that can be used as follows: `instanceOfApprovalResult.copyWith(...)` or like so:`instanceOfApprovalResult.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ApprovalResultCWProxy get copyWith => _$ApprovalResultCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ApprovalResult _$ApprovalResultFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ApprovalResult', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['outcome', 'approval']);
      final val = ApprovalResult(
        outcome: $checkedConvert(
          'outcome',
          (v) => $enumDecode(_$ApprovalResultOutcomeEnumEnumMap, v),
        ),
        approval: $checkedConvert(
          'approval',
          (v) =>
              v == null ? null : Approval.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$ApprovalResultToJson(ApprovalResult instance) =>
    <String, dynamic>{
      'outcome': _$ApprovalResultOutcomeEnumEnumMap[instance.outcome]!,
      'approval': instance.approval?.toJson(),
    };

const _$ApprovalResultOutcomeEnumEnumMap = {
  ApprovalResultOutcomeEnum.COMMITTED: 'COMMITTED',
  ApprovalResultOutcomeEnum.QUEUED: 'QUEUED',
};
