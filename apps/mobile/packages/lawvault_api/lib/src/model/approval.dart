//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/approval_status.dart';
import 'package:lawvault_api/src/model/approval_decisions_inner.dart';
import 'package:lawvault_api/src/model/approval_evidence.dart';
import 'package:lawvault_api/src/model/person_ref.dart';
import 'package:lawvault_api/src/model/approval_kind.dart';
import 'package:lawvault_api/src/model/approval_can.dart';
import 'package:lawvault_api/src/model/org_code.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'approval.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Approval {
  /// Returns a new [Approval] instance.
  Approval({
    required this.id,

    required this.kind,

    required this.status,

    required this.evidence,

    required this.caseCode,

    required this.requester,

    required this.toOrg,

    required this.reason,

    required this.required_,

    required this.approvedCount,

    required this.decisions,

    required this.expiresAt,

    required this.createdAt,

    required this.ledgerTxId,

    required this.can,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'kind', required: true, includeIfNull: false)
  final ApprovalKind kind;

  @JsonKey(name: r'status', required: true, includeIfNull: false)
  final ApprovalStatus status;

  @JsonKey(name: r'evidence', required: true, includeIfNull: false)
  final ApprovalEvidence evidence;

  @JsonKey(name: r'caseCode', required: true, includeIfNull: false)
  final String caseCode;

  @JsonKey(name: r'requester', required: true, includeIfNull: true)
  final PersonRef? requester;

  @JsonKey(name: r'toOrg', required: true, includeIfNull: true)
  final OrgCode? toOrg;

  @JsonKey(name: r'reason', required: true, includeIfNull: false)
  final String reason;

  /// Approvals needed (two for disposition).
  @JsonKey(name: r'required', required: true, includeIfNull: false)
  final int required_;

  @JsonKey(name: r'approvedCount', required: true, includeIfNull: false)
  final int approvedCount;

  @JsonKey(name: r'decisions', required: true, includeIfNull: false)
  final List<ApprovalDecisionsInner> decisions;

  @JsonKey(name: r'expiresAt', required: true, includeIfNull: false)
  final DateTime expiresAt;

  @JsonKey(name: r'createdAt', required: true, includeIfNull: false)
  final DateTime createdAt;

  @JsonKey(name: r'ledgerTxId', required: true, includeIfNull: false)
  final String ledgerTxId;

  @JsonKey(name: r'can', required: true, includeIfNull: false)
  final ApprovalCan can;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Approval &&
          other.id == id &&
          other.kind == kind &&
          other.status == status &&
          other.evidence == evidence &&
          other.caseCode == caseCode &&
          other.requester == requester &&
          other.toOrg == toOrg &&
          other.reason == reason &&
          other.required_ == required_ &&
          other.approvedCount == approvedCount &&
          other.decisions == decisions &&
          other.expiresAt == expiresAt &&
          other.createdAt == createdAt &&
          other.ledgerTxId == ledgerTxId &&
          other.can == can;

  @override
  int get hashCode =>
      id.hashCode +
      kind.hashCode +
      status.hashCode +
      evidence.hashCode +
      caseCode.hashCode +
      (requester == null ? 0 : requester.hashCode) +
      (toOrg == null ? 0 : toOrg.hashCode) +
      reason.hashCode +
      required_.hashCode +
      approvedCount.hashCode +
      decisions.hashCode +
      expiresAt.hashCode +
      createdAt.hashCode +
      ledgerTxId.hashCode +
      can.hashCode;

  factory Approval.fromJson(Map<String, dynamic> json) =>
      _$ApprovalFromJson(json);

  Map<String, dynamic> toJson() => _$ApprovalToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
