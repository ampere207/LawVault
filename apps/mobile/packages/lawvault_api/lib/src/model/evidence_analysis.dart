//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/analysis_run.dart';
import 'package:lawvault_api/src/model/analysis_job.dart';
import 'package:lawvault_api/src/model/extracted_content.dart';
import 'package:lawvault_api/src/model/derivative.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'evidence_analysis.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class EvidenceAnalysis {
  /// Returns a new [EvidenceAnalysis] instance.
  EvidenceAnalysis({
    required this.evidenceId,

    required this.originalSha256,

    required this.jobs,

    required this.runs,

    required this.extracted,

    required this.derivatives,
  });

  @JsonKey(name: r'evidenceId', required: true, includeIfNull: false)
  final String evidenceId;

  @JsonKey(name: r'originalSha256', required: true, includeIfNull: false)
  final String originalSha256;

  @JsonKey(name: r'jobs', required: true, includeIfNull: false)
  final List<AnalysisJob> jobs;

  @JsonKey(name: r'runs', required: true, includeIfNull: false)
  final List<AnalysisRun> runs;

  @JsonKey(name: r'extracted', required: true, includeIfNull: false)
  final List<ExtractedContent> extracted;

  @JsonKey(name: r'derivatives', required: true, includeIfNull: false)
  final List<Derivative> derivatives;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EvidenceAnalysis &&
          other.evidenceId == evidenceId &&
          other.originalSha256 == originalSha256 &&
          other.jobs == jobs &&
          other.runs == runs &&
          other.extracted == extracted &&
          other.derivatives == derivatives;

  @override
  int get hashCode =>
      evidenceId.hashCode +
      originalSha256.hashCode +
      jobs.hashCode +
      runs.hashCode +
      extracted.hashCode +
      derivatives.hashCode;

  factory EvidenceAnalysis.fromJson(Map<String, dynamic> json) =>
      _$EvidenceAnalysisFromJson(json);

  Map<String, dynamic> toJson() => _$EvidenceAnalysisToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
