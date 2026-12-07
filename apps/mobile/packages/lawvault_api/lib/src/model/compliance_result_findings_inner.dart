//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'compliance_result_findings_inner.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ComplianceResultFindingsInner {
  /// Returns a new [ComplianceResultFindingsInner] instance.
  ComplianceResultFindingsInner({
    required this.evidenceIds,

    required this.taskIds,

    required this.detail,
  });

  @JsonKey(name: r'evidenceIds', required: true, includeIfNull: false)
  final List<String> evidenceIds;

  @JsonKey(name: r'taskIds', required: true, includeIfNull: false)
  final List<String> taskIds;

  @JsonKey(name: r'detail', required: true, includeIfNull: false)
  final String detail;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ComplianceResultFindingsInner &&
          other.evidenceIds == evidenceIds &&
          other.taskIds == taskIds &&
          other.detail == detail;

  @override
  int get hashCode => evidenceIds.hashCode + taskIds.hashCode + detail.hashCode;

  factory ComplianceResultFindingsInner.fromJson(Map<String, dynamic> json) =>
      _$ComplianceResultFindingsInnerFromJson(json);

  Map<String, dynamic> toJson() => _$ComplianceResultFindingsInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
