//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/legal_ref.dart';
import 'package:lawvault_api/src/model/compliance_result_findings_inner.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'compliance_result.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ComplianceResult {
  /// Returns a new [ComplianceResult] instance.
  ComplianceResult({
    required this.ruleId,

    required this.title,

    required this.severity,

    required this.status,

    required this.legalRef,

    required this.message,

    required this.remediation,

    required this.findings,

    required this.verifiedByCounsel,
  });

  @JsonKey(name: r'ruleId', required: true, includeIfNull: false)
  final String ruleId;

  @JsonKey(name: r'title', required: true, includeIfNull: false)
  final String title;

  @JsonKey(name: r'severity', required: true, includeIfNull: false)
  final ComplianceResultSeverityEnum severity;

  /// NOT_EVALUATED: LawVault lacks the data to decide; a person must.
  @JsonKey(name: r'status', required: true, includeIfNull: false)
  final ComplianceResultStatusEnum status;

  /// null for procedural (non-statutory) rules.
  @JsonKey(name: r'legalRef', required: true, includeIfNull: true)
  final LegalRef? legalRef;

  @JsonKey(name: r'message', required: true, includeIfNull: false)
  final String message;

  @JsonKey(name: r'remediation', required: true, includeIfNull: false)
  final String remediation;

  @JsonKey(name: r'findings', required: true, includeIfNull: false)
  final List<ComplianceResultFindingsInner> findings;

  @JsonKey(name: r'verifiedByCounsel', required: true, includeIfNull: false)
  final bool verifiedByCounsel;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ComplianceResult &&
          other.ruleId == ruleId &&
          other.title == title &&
          other.severity == severity &&
          other.status == status &&
          other.legalRef == legalRef &&
          other.message == message &&
          other.remediation == remediation &&
          other.findings == findings &&
          other.verifiedByCounsel == verifiedByCounsel;

  @override
  int get hashCode =>
      ruleId.hashCode +
      title.hashCode +
      severity.hashCode +
      status.hashCode +
      (legalRef == null ? 0 : legalRef.hashCode) +
      message.hashCode +
      remediation.hashCode +
      findings.hashCode +
      verifiedByCounsel.hashCode;

  factory ComplianceResult.fromJson(Map<String, dynamic> json) =>
      _$ComplianceResultFromJson(json);

  Map<String, dynamic> toJson() => _$ComplianceResultToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum ComplianceResultSeverityEnum {
  @JsonValue(r'INFO')
  INFO(r'INFO'),
  @JsonValue(r'WARN')
  WARN(r'WARN'),
  @JsonValue(r'BLOCKER')
  BLOCKER(r'BLOCKER');

  const ComplianceResultSeverityEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

/// NOT_EVALUATED: LawVault lacks the data to decide; a person must.
enum ComplianceResultStatusEnum {
  @JsonValue(r'PASS')
  PASS(r'PASS'),
  @JsonValue(r'FLAG')
  FLAG(r'FLAG'),
  @JsonValue(r'NOT_EVALUATED')
  NOT_EVALUATED(r'NOT_EVALUATED');

  const ComplianceResultStatusEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
