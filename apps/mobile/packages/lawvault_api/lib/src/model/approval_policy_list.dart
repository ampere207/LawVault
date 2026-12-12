//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/approval_policy.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'approval_policy_list.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ApprovalPolicyList {
  /// Returns a new [ApprovalPolicyList] instance.
  ApprovalPolicyList({
    required this.items,

    required this.maxApprovers,

    required this.maxTtlHours,
  });

  @JsonKey(name: r'items', required: true, includeIfNull: false)
  final List<ApprovalPolicy> items;

  @JsonKey(name: r'maxApprovers', required: true, includeIfNull: false)
  final int maxApprovers;

  @JsonKey(name: r'maxTtlHours', required: true, includeIfNull: false)
  final int maxTtlHours;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ApprovalPolicyList &&
          other.items == items &&
          other.maxApprovers == maxApprovers &&
          other.maxTtlHours == maxTtlHours;

  @override
  int get hashCode =>
      items.hashCode + maxApprovers.hashCode + maxTtlHours.hashCode;

  factory ApprovalPolicyList.fromJson(Map<String, dynamic> json) =>
      _$ApprovalPolicyListFromJson(json);

  Map<String, dynamic> toJson() => _$ApprovalPolicyListToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
