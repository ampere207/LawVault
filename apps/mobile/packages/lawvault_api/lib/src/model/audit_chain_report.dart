//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'audit_chain_report.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AuditChainReport {
  /// Returns a new [AuditChainReport] instance.
  AuditChainReport({
    required this.checked,

    required this.valid,

    required this.firstBrokenSeq,
  });

  @JsonKey(name: r'checked', required: true, includeIfNull: false)
  final int checked;

  @JsonKey(name: r'valid', required: true, includeIfNull: false)
  final bool valid;

  @JsonKey(name: r'firstBrokenSeq', required: true, includeIfNull: true)
  final String? firstBrokenSeq;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AuditChainReport &&
          other.checked == checked &&
          other.valid == valid &&
          other.firstBrokenSeq == firstBrokenSeq;

  @override
  int get hashCode =>
      checked.hashCode +
      valid.hashCode +
      (firstBrokenSeq == null ? 0 : firstBrokenSeq.hashCode);

  factory AuditChainReport.fromJson(Map<String, dynamic> json) =>
      _$AuditChainReportFromJson(json);

  Map<String, dynamic> toJson() => _$AuditChainReportToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
