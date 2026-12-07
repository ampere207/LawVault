//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'compliance_report_summary.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ComplianceReportSummary {
  /// Returns a new [ComplianceReportSummary] instance.
  ComplianceReportSummary({
    required this.blockers,

    required this.warnings,

    required this.info,

    required this.notEvaluated,

    required this.passed,
  });

  @JsonKey(name: r'blockers', required: true, includeIfNull: false)
  final int blockers;

  @JsonKey(name: r'warnings', required: true, includeIfNull: false)
  final int warnings;

  @JsonKey(name: r'info', required: true, includeIfNull: false)
  final int info;

  @JsonKey(name: r'notEvaluated', required: true, includeIfNull: false)
  final int notEvaluated;

  @JsonKey(name: r'passed', required: true, includeIfNull: false)
  final int passed;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ComplianceReportSummary &&
          other.blockers == blockers &&
          other.warnings == warnings &&
          other.info == info &&
          other.notEvaluated == notEvaluated &&
          other.passed == passed;

  @override
  int get hashCode =>
      blockers.hashCode +
      warnings.hashCode +
      info.hashCode +
      notEvaluated.hashCode +
      passed.hashCode;

  factory ComplianceReportSummary.fromJson(Map<String, dynamic> json) =>
      _$ComplianceReportSummaryFromJson(json);

  Map<String, dynamic> toJson() => _$ComplianceReportSummaryToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
