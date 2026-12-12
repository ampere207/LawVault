//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/audit_batch.dart';
import 'package:lawvault_api/src/model/audit_batch_report_chain.dart';
import 'package:lawvault_api/src/model/audit_batch_report_ledger.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'audit_batch_report.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AuditBatchReport {
  /// Returns a new [AuditBatchReport] instance.
  AuditBatchReport({
    required this.batch,

    required this.eventsFound,

    required this.recomputedRoot,

    required this.rootMatches,

    required this.chain,

    required this.ledger,

    required this.valid,
  });

  @JsonKey(name: r'batch', required: true, includeIfNull: false)
  final AuditBatch batch;

  /// Events now present in the batch range.
  @JsonKey(name: r'eventsFound', required: true, includeIfNull: false)
  final int eventsFound;

  @JsonKey(name: r'recomputedRoot', required: true, includeIfNull: true)
  final String? recomputedRoot;

  /// Root recomputed from the events now equals the frozen root (and the count agrees).
  @JsonKey(name: r'rootMatches', required: true, includeIfNull: false)
  final bool rootMatches;

  @JsonKey(name: r'chain', required: true, includeIfNull: false)
  final AuditBatchReportChain chain;

  @JsonKey(name: r'ledger', required: true, includeIfNull: false)
  final AuditBatchReportLedger ledger;

  @JsonKey(name: r'valid', required: true, includeIfNull: false)
  final bool valid;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AuditBatchReport &&
          other.batch == batch &&
          other.eventsFound == eventsFound &&
          other.recomputedRoot == recomputedRoot &&
          other.rootMatches == rootMatches &&
          other.chain == chain &&
          other.ledger == ledger &&
          other.valid == valid;

  @override
  int get hashCode =>
      batch.hashCode +
      eventsFound.hashCode +
      (recomputedRoot == null ? 0 : recomputedRoot.hashCode) +
      rootMatches.hashCode +
      chain.hashCode +
      ledger.hashCode +
      valid.hashCode;

  factory AuditBatchReport.fromJson(Map<String, dynamic> json) =>
      _$AuditBatchReportFromJson(json);

  Map<String, dynamic> toJson() => _$AuditBatchReportToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
