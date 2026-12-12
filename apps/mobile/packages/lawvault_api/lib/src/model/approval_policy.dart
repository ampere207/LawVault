//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/person_ref.dart';
import 'package:lawvault_api/src/model/approval_kind.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'approval_policy.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ApprovalPolicy {
  /// Returns a new [ApprovalPolicy] instance.
  ApprovalPolicy({
    required this.kind,

    required this.requiredApprovers,

    required this.ttlHours,

    required this.minimumApprovers,

    required this.updatedAt,

    required this.updatedBy,
  });

  @JsonKey(name: r'kind', required: true, includeIfNull: false)
  final ApprovalKind kind;

  /// Distinct supervisors who must approve.
  @JsonKey(name: r'requiredApprovers', required: true, includeIfNull: false)
  final int requiredApprovers;

  /// How long a new request stays open.
  @JsonKey(name: r'ttlHours', required: true, includeIfNull: false)
  final int ttlHours;

  /// Fixed in the chaincode; a policy can never go below it.
  @JsonKey(name: r'minimumApprovers', required: true, includeIfNull: false)
  final int minimumApprovers;

  @JsonKey(name: r'updatedAt', required: true, includeIfNull: false)
  final DateTime updatedAt;

  @JsonKey(name: r'updatedBy', required: true, includeIfNull: true)
  final PersonRef? updatedBy;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ApprovalPolicy &&
          other.kind == kind &&
          other.requiredApprovers == requiredApprovers &&
          other.ttlHours == ttlHours &&
          other.minimumApprovers == minimumApprovers &&
          other.updatedAt == updatedAt &&
          other.updatedBy == updatedBy;

  @override
  int get hashCode =>
      kind.hashCode +
      requiredApprovers.hashCode +
      ttlHours.hashCode +
      minimumApprovers.hashCode +
      updatedAt.hashCode +
      (updatedBy == null ? 0 : updatedBy.hashCode);

  factory ApprovalPolicy.fromJson(Map<String, dynamic> json) =>
      _$ApprovalPolicyFromJson(json);

  Map<String, dynamic> toJson() => _$ApprovalPolicyToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
