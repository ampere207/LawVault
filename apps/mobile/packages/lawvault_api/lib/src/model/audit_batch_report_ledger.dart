//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'audit_batch_report_ledger.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AuditBatchReportLedger {
  /// Returns a new [AuditBatchReportLedger] instance.
  AuditBatchReportLedger({required this.state, required this.merkleRoot});

  /// UNAVAILABLE: the ledger could not be asked; not a mismatch.
  @JsonKey(name: r'state', required: true, includeIfNull: false)
  final AuditBatchReportLedgerStateEnum state;

  @JsonKey(name: r'merkleRoot', required: true, includeIfNull: true)
  final String? merkleRoot;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AuditBatchReportLedger &&
          other.state == state &&
          other.merkleRoot == merkleRoot;

  @override
  int get hashCode =>
      state.hashCode + (merkleRoot == null ? 0 : merkleRoot.hashCode);

  factory AuditBatchReportLedger.fromJson(Map<String, dynamic> json) =>
      _$AuditBatchReportLedgerFromJson(json);

  Map<String, dynamic> toJson() => _$AuditBatchReportLedgerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

/// UNAVAILABLE: the ledger could not be asked; not a mismatch.
enum AuditBatchReportLedgerStateEnum {
  @JsonValue(r'MATCHES')
  MATCHES(r'MATCHES'),
  @JsonValue(r'DIFFERS')
  DIFFERS(r'DIFFERS'),
  @JsonValue(r'NOT_RECORDED')
  NOT_RECORDED(r'NOT_RECORDED'),
  @JsonValue(r'UNAVAILABLE')
  UNAVAILABLE(r'UNAVAILABLE');

  const AuditBatchReportLedgerStateEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
