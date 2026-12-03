//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/analysis_status.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'analysis_run.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AnalysisRun {
  /// Returns a new [AnalysisRun] instance.
  AnalysisRun({
    required this.id,

    required this.jobId,

    required this.pipeline,

    required this.tool,

    required this.toolVersion,

    required this.modelName,

    required this.modelVersion,

    required this.modelWeightsSha256,

    required this.configJson,

    required this.configSha256,

    required this.inputSha256,

    required this.outputSha256,

    required this.startedAt,

    required this.finishedAt,

    required this.host,

    required this.status,

    required this.warnings,

    required this.limitations,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'jobId', required: true, includeIfNull: false)
  final String jobId;

  @JsonKey(name: r'pipeline', required: true, includeIfNull: false)
  final String pipeline;

  @JsonKey(name: r'tool', required: true, includeIfNull: false)
  final String tool;

  @JsonKey(name: r'toolVersion', required: true, includeIfNull: false)
  final String toolVersion;

  @JsonKey(name: r'modelName', required: true, includeIfNull: true)
  final String? modelName;

  @JsonKey(name: r'modelVersion', required: true, includeIfNull: true)
  final String? modelVersion;

  @JsonKey(name: r'modelWeightsSha256', required: true, includeIfNull: true)
  final String? modelWeightsSha256;

  /// The exact configuration the step ran with (JSON text).
  @JsonKey(name: r'configJson', required: true, includeIfNull: false)
  final String configJson;

  @JsonKey(name: r'configSha256', required: true, includeIfNull: false)
  final String configSha256;

  @JsonKey(name: r'inputSha256', required: true, includeIfNull: false)
  final List<String> inputSha256;

  @JsonKey(name: r'outputSha256', required: true, includeIfNull: false)
  final List<String> outputSha256;

  @JsonKey(name: r'startedAt', required: true, includeIfNull: false)
  final DateTime startedAt;

  @JsonKey(name: r'finishedAt', required: true, includeIfNull: false)
  final DateTime finishedAt;

  @JsonKey(name: r'host', required: true, includeIfNull: false)
  final String host;

  @JsonKey(name: r'status', required: true, includeIfNull: false)
  final AnalysisStatus status;

  @JsonKey(name: r'warnings', required: true, includeIfNull: false)
  final List<String> warnings;

  @JsonKey(name: r'limitations', required: true, includeIfNull: true)
  final String? limitations;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AnalysisRun &&
          other.id == id &&
          other.jobId == jobId &&
          other.pipeline == pipeline &&
          other.tool == tool &&
          other.toolVersion == toolVersion &&
          other.modelName == modelName &&
          other.modelVersion == modelVersion &&
          other.modelWeightsSha256 == modelWeightsSha256 &&
          other.configJson == configJson &&
          other.configSha256 == configSha256 &&
          other.inputSha256 == inputSha256 &&
          other.outputSha256 == outputSha256 &&
          other.startedAt == startedAt &&
          other.finishedAt == finishedAt &&
          other.host == host &&
          other.status == status &&
          other.warnings == warnings &&
          other.limitations == limitations;

  @override
  int get hashCode =>
      id.hashCode +
      jobId.hashCode +
      pipeline.hashCode +
      tool.hashCode +
      toolVersion.hashCode +
      (modelName == null ? 0 : modelName.hashCode) +
      (modelVersion == null ? 0 : modelVersion.hashCode) +
      (modelWeightsSha256 == null ? 0 : modelWeightsSha256.hashCode) +
      configJson.hashCode +
      configSha256.hashCode +
      inputSha256.hashCode +
      outputSha256.hashCode +
      startedAt.hashCode +
      finishedAt.hashCode +
      host.hashCode +
      status.hashCode +
      warnings.hashCode +
      (limitations == null ? 0 : limitations.hashCode);

  factory AnalysisRun.fromJson(Map<String, dynamic> json) =>
      _$AnalysisRunFromJson(json);

  Map<String, dynamic> toJson() => _$AnalysisRunToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
