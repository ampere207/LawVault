//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/compliance_result.dart';
import 'package:lawvault_api/src/model/compliance_report_summary.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'compliance_report.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ComplianceReport {
  /// Returns a new [ComplianceReport] instance.
  ComplianceReport({
    required this.caseId,

    required this.ruleSet,

    required this.evaluatedAt,

    required this.summary,

    required this.results,

    required this.notice,
  });

  @JsonKey(name: r'caseId', required: true, includeIfNull: false)
  final String caseId;

  @JsonKey(name: r'ruleSet', required: true, includeIfNull: false)
  final String ruleSet;

  @JsonKey(name: r'evaluatedAt', required: true, includeIfNull: false)
  final DateTime evaluatedAt;

  @JsonKey(name: r'summary', required: true, includeIfNull: false)
  final ComplianceReportSummary summary;

  @JsonKey(name: r'results', required: true, includeIfNull: false)
  final List<ComplianceResult> results;

  @JsonKey(name: r'notice', required: true, includeIfNull: false)
  final String notice;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ComplianceReport &&
          other.caseId == caseId &&
          other.ruleSet == ruleSet &&
          other.evaluatedAt == evaluatedAt &&
          other.summary == summary &&
          other.results == results &&
          other.notice == notice;

  @override
  int get hashCode =>
      caseId.hashCode +
      ruleSet.hashCode +
      evaluatedAt.hashCode +
      summary.hashCode +
      results.hashCode +
      notice.hashCode;

  factory ComplianceReport.fromJson(Map<String, dynamic> json) =>
      _$ComplianceReportFromJson(json);

  Map<String, dynamic> toJson() => _$ComplianceReportToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
