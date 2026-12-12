//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'update_approval_policy_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class UpdateApprovalPolicyRequest {
  /// Returns a new [UpdateApprovalPolicyRequest] instance.
  UpdateApprovalPolicyRequest({
    required this.requiredApprovers,

    required this.ttlHours,

    required this.reason,
  });

  // minimum: 1
  // maximum: 5
  @JsonKey(name: r'requiredApprovers', required: true, includeIfNull: false)
  final int requiredApprovers;

  // minimum: 1
  // maximum: 72
  @JsonKey(name: r'ttlHours', required: true, includeIfNull: false)
  final int ttlHours;

  @JsonKey(name: r'reason', required: true, includeIfNull: false)
  final String reason;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UpdateApprovalPolicyRequest &&
          other.requiredApprovers == requiredApprovers &&
          other.ttlHours == ttlHours &&
          other.reason == reason;

  @override
  int get hashCode =>
      requiredApprovers.hashCode + ttlHours.hashCode + reason.hashCode;

  factory UpdateApprovalPolicyRequest.fromJson(Map<String, dynamic> json) =>
      _$UpdateApprovalPolicyRequestFromJson(json);

  Map<String, dynamic> toJson() => _$UpdateApprovalPolicyRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
