//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/custody_timeline_pending.dart';
import 'package:lawvault_api/src/model/person_ref.dart';
import 'package:lawvault_api/src/model/org_code.dart';
import 'package:lawvault_api/src/model/queued_ledger_op.dart';
import 'package:lawvault_api/src/model/custody_event.dart';
import 'package:lawvault_api/src/model/custody_timeline_approvals.dart';
import 'package:lawvault_api/src/model/custody_timeline_can.dart';
import 'package:lawvault_api/src/model/evidence_status.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'custody_timeline.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CustodyTimeline {
  /// Returns a new [CustodyTimeline] instance.
  CustodyTimeline({
    required this.evidenceId,

    required this.status,

    required this.onLedger,

    required this.holderOrg,

    required this.holder,

    required this.pending,

    required this.events,

    required this.queued,

    required this.legalHold,

    required this.can,

    required this.approvals,
  });

  @JsonKey(name: r'evidenceId', required: true, includeIfNull: false)
  final String evidenceId;

  @JsonKey(name: r'status', required: true, includeIfNull: false)
  final EvidenceStatus status;

  @JsonKey(name: r'onLedger', required: true, includeIfNull: false)
  final bool onLedger;

  @JsonKey(name: r'holderOrg', required: true, includeIfNull: true)
  final OrgCode? holderOrg;

  @JsonKey(name: r'holder', required: true, includeIfNull: true)
  final PersonRef? holder;

  @JsonKey(name: r'pending', required: true, includeIfNull: true)
  final CustodyTimelinePending? pending;

  @JsonKey(name: r'events', required: true, includeIfNull: false)
  final List<CustodyEvent> events;

  /// Submissions not yet committed (never shown as done).
  @JsonKey(name: r'queued', required: true, includeIfNull: false)
  final List<QueuedLedgerOp> queued;

  @JsonKey(name: r'legalHold', required: true, includeIfNull: false)
  final bool legalHold;

  @JsonKey(name: r'can', required: true, includeIfNull: false)
  final CustodyTimelineCan can;

  @JsonKey(name: r'approvals', required: true, includeIfNull: false)
  final CustodyTimelineApprovals approvals;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CustodyTimeline &&
          other.evidenceId == evidenceId &&
          other.status == status &&
          other.onLedger == onLedger &&
          other.holderOrg == holderOrg &&
          other.holder == holder &&
          other.pending == pending &&
          other.events == events &&
          other.queued == queued &&
          other.legalHold == legalHold &&
          other.can == can &&
          other.approvals == approvals;

  @override
  int get hashCode =>
      evidenceId.hashCode +
      status.hashCode +
      onLedger.hashCode +
      (holderOrg == null ? 0 : holderOrg.hashCode) +
      (holder == null ? 0 : holder.hashCode) +
      (pending == null ? 0 : pending.hashCode) +
      events.hashCode +
      queued.hashCode +
      legalHold.hashCode +
      can.hashCode +
      approvals.hashCode;

  factory CustodyTimeline.fromJson(Map<String, dynamic> json) =>
      _$CustodyTimelineFromJson(json);

  Map<String, dynamic> toJson() => _$CustodyTimelineToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
