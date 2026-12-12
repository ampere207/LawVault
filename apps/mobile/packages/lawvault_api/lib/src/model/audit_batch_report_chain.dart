//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'audit_batch_report_chain.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AuditBatchReportChain {
  /// Returns a new [AuditBatchReportChain] instance.
  AuditBatchReportChain({required this.valid, required this.firstBrokenSeq});

  @JsonKey(name: r'valid', required: true, includeIfNull: false)
  final bool valid;

  @JsonKey(name: r'firstBrokenSeq', required: true, includeIfNull: true)
  final String? firstBrokenSeq;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AuditBatchReportChain &&
          other.valid == valid &&
          other.firstBrokenSeq == firstBrokenSeq;

  @override
  int get hashCode =>
      valid.hashCode + (firstBrokenSeq == null ? 0 : firstBrokenSeq.hashCode);

  factory AuditBatchReportChain.fromJson(Map<String, dynamic> json) =>
      _$AuditBatchReportChainFromJson(json);

  Map<String, dynamic> toJson() => _$AuditBatchReportChainToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
