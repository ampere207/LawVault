//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/person_ref.dart';
import 'package:lawvault_api/src/model/org_code.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'custody_event.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CustodyEvent {
  /// Returns a new [CustodyEvent] instance.
  CustodyEvent({
    required this.seq,

    required this.type,

    required this.actorOrg,

    required this.actor,

    required this.actorRole,

    required this.fromOrg,

    required this.toOrg,

    required this.toUser,

    required this.reason,

    required this.refSeq,

    required this.ledgerTxId,

    required this.blockNumber,

    required this.occurredAt,
  });

  @JsonKey(name: r'seq', required: true, includeIfNull: false)
  final int seq;

  @JsonKey(name: r'type', required: true, includeIfNull: false)
  final String type;

  @JsonKey(name: r'actorOrg', required: true, includeIfNull: false)
  final OrgCode actorOrg;

  @JsonKey(name: r'actor', required: true, includeIfNull: true)
  final PersonRef? actor;

  @JsonKey(name: r'actorRole', required: true, includeIfNull: false)
  final String actorRole;

  @JsonKey(name: r'fromOrg', required: true, includeIfNull: true)
  final OrgCode? fromOrg;

  @JsonKey(name: r'toOrg', required: true, includeIfNull: true)
  final OrgCode? toOrg;

  @JsonKey(name: r'toUser', required: true, includeIfNull: true)
  final PersonRef? toUser;

  @JsonKey(name: r'reason', required: true, includeIfNull: true)
  final String? reason;

  @JsonKey(name: r'refSeq', required: true, includeIfNull: true)
  final int? refSeq;

  @JsonKey(name: r'ledgerTxId', required: true, includeIfNull: false)
  final String ledgerTxId;

  /// Fabric block (decimal string); null for replayed receipts.
  @JsonKey(name: r'blockNumber', required: true, includeIfNull: true)
  final String? blockNumber;

  /// Ledger transaction timestamp.
  @JsonKey(name: r'occurredAt', required: true, includeIfNull: false)
  final DateTime occurredAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CustodyEvent &&
          other.seq == seq &&
          other.type == type &&
          other.actorOrg == actorOrg &&
          other.actor == actor &&
          other.actorRole == actorRole &&
          other.fromOrg == fromOrg &&
          other.toOrg == toOrg &&
          other.toUser == toUser &&
          other.reason == reason &&
          other.refSeq == refSeq &&
          other.ledgerTxId == ledgerTxId &&
          other.blockNumber == blockNumber &&
          other.occurredAt == occurredAt;

  @override
  int get hashCode =>
      seq.hashCode +
      type.hashCode +
      actorOrg.hashCode +
      (actor == null ? 0 : actor.hashCode) +
      actorRole.hashCode +
      (fromOrg == null ? 0 : fromOrg.hashCode) +
      (toOrg == null ? 0 : toOrg.hashCode) +
      (toUser == null ? 0 : toUser.hashCode) +
      (reason == null ? 0 : reason.hashCode) +
      (refSeq == null ? 0 : refSeq.hashCode) +
      ledgerTxId.hashCode +
      (blockNumber == null ? 0 : blockNumber.hashCode) +
      occurredAt.hashCode;

  factory CustodyEvent.fromJson(Map<String, dynamic> json) =>
      _$CustodyEventFromJson(json);

  Map<String, dynamic> toJson() => _$CustodyEventToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
