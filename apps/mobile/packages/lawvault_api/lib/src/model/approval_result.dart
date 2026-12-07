//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/approval.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'approval_result.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ApprovalResult {
  /// Returns a new [ApprovalResult] instance.
  ApprovalResult({required this.outcome, required this.approval});

  /// QUEUED: the ledger was unreachable; retried automatically, not yet in effect.
  @JsonKey(name: r'outcome', required: true, includeIfNull: false)
  final ApprovalResultOutcomeEnum outcome;

  @JsonKey(name: r'approval', required: true, includeIfNull: true)
  final Approval? approval;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ApprovalResult &&
          other.outcome == outcome &&
          other.approval == approval;

  @override
  int get hashCode =>
      outcome.hashCode + (approval == null ? 0 : approval.hashCode);

  factory ApprovalResult.fromJson(Map<String, dynamic> json) =>
      _$ApprovalResultFromJson(json);

  Map<String, dynamic> toJson() => _$ApprovalResultToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

/// QUEUED: the ledger was unreachable; retried automatically, not yet in effect.
enum ApprovalResultOutcomeEnum {
  @JsonValue(r'COMMITTED')
  COMMITTED(r'COMMITTED'),
  @JsonValue(r'QUEUED')
  QUEUED(r'QUEUED');

  const ApprovalResultOutcomeEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
