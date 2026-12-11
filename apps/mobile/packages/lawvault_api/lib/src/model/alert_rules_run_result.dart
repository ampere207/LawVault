//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/alert_rules_run_result_reconcile.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'alert_rules_run_result.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AlertRulesRunResult {
  /// Returns a new [AlertRulesRunResult] instance.
  AlertRulesRunResult({
    required this.approvalsPending,

    required this.transfersNotAccepted,

    required this.anchorFailures,

    required this.ledgerRefusals,

    required this.reconcile,
  });

  /// New \"approval pending\" alerts (INFO).
  @JsonKey(name: r'approvalsPending', required: true, includeIfNull: false)
  final int approvalsPending;

  /// New \"custody transfer not accepted\" alerts (WARN).
  @JsonKey(name: r'transfersNotAccepted', required: true, includeIfNull: false)
  final int transfersNotAccepted;

  /// New anchor failure alerts (WARN).
  @JsonKey(name: r'anchorFailures', required: true, includeIfNull: false)
  final int anchorFailures;

  /// New alerts for ledger submissions the chaincode refused (CRITICAL divergence).
  @JsonKey(name: r'ledgerRefusals', required: true, includeIfNull: false)
  final int ledgerRefusals;

  @JsonKey(name: r'reconcile', required: true, includeIfNull: true)
  final AlertRulesRunResultReconcile? reconcile;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AlertRulesRunResult &&
          other.approvalsPending == approvalsPending &&
          other.transfersNotAccepted == transfersNotAccepted &&
          other.anchorFailures == anchorFailures &&
          other.ledgerRefusals == ledgerRefusals &&
          other.reconcile == reconcile;

  @override
  int get hashCode =>
      approvalsPending.hashCode +
      transfersNotAccepted.hashCode +
      anchorFailures.hashCode +
      ledgerRefusals.hashCode +
      (reconcile == null ? 0 : reconcile.hashCode);

  factory AlertRulesRunResult.fromJson(Map<String, dynamic> json) =>
      _$AlertRulesRunResultFromJson(json);

  Map<String, dynamic> toJson() => _$AlertRulesRunResultToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
