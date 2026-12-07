//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/approval_kind.dart';
import 'package:lawvault_api/src/model/org_code.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'create_approval_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CreateApprovalRequest {
  /// Returns a new [CreateApprovalRequest] instance.
  CreateApprovalRequest({
    required this.kind,

    required this.evidenceId,

    this.toOrg,

    required this.reason,
  });

  @JsonKey(name: r'kind', required: true, includeIfNull: false)
  final ApprovalKind kind;

  @JsonKey(name: r'evidenceId', required: true, includeIfNull: false)
  final String evidenceId;

  /// Destination, for TRANSFER only.
  @JsonKey(name: r'toOrg', required: false, includeIfNull: false)
  final OrgCode? toOrg;

  @JsonKey(name: r'reason', required: true, includeIfNull: false)
  final String reason;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CreateApprovalRequest &&
          other.kind == kind &&
          other.evidenceId == evidenceId &&
          other.toOrg == toOrg &&
          other.reason == reason;

  @override
  int get hashCode =>
      kind.hashCode + evidenceId.hashCode + toOrg.hashCode + reason.hashCode;

  factory CreateApprovalRequest.fromJson(Map<String, dynamic> json) =>
      _$CreateApprovalRequestFromJson(json);

  Map<String, dynamic> toJson() => _$CreateApprovalRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
