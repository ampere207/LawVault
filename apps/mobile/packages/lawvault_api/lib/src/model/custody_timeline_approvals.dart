//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/approval_need.dart';
import 'package:lawvault_api/src/model/custody_timeline_approvals_transfers_inner.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'custody_timeline_approvals.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CustodyTimelineApprovals {
  /// Returns a new [CustodyTimelineApprovals] instance.
  CustodyTimelineApprovals({
    required this.crossOrgTransfer,

    required this.transfers,

    required this.setLegalHold,

    required this.releaseLegalHold,

    required this.dispose,
  });

  /// For a transfer to another organisation; see `transfers` for destinations already requested.
  @JsonKey(name: r'crossOrgTransfer', required: true, includeIfNull: false)
  final ApprovalNeed crossOrgTransfer;

  @JsonKey(name: r'transfers', required: true, includeIfNull: false)
  final List<CustodyTimelineApprovalsTransfersInner> transfers;

  @JsonKey(name: r'setLegalHold', required: true, includeIfNull: false)
  final ApprovalNeed setLegalHold;

  @JsonKey(name: r'releaseLegalHold', required: true, includeIfNull: false)
  final ApprovalNeed releaseLegalHold;

  @JsonKey(name: r'dispose', required: true, includeIfNull: false)
  final ApprovalNeed dispose;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CustodyTimelineApprovals &&
          other.crossOrgTransfer == crossOrgTransfer &&
          other.transfers == transfers &&
          other.setLegalHold == setLegalHold &&
          other.releaseLegalHold == releaseLegalHold &&
          other.dispose == dispose;

  @override
  int get hashCode =>
      crossOrgTransfer.hashCode +
      transfers.hashCode +
      setLegalHold.hashCode +
      releaseLegalHold.hashCode +
      dispose.hashCode;

  factory CustodyTimelineApprovals.fromJson(Map<String, dynamic> json) =>
      _$CustodyTimelineApprovalsFromJson(json);

  Map<String, dynamic> toJson() => _$CustodyTimelineApprovalsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
