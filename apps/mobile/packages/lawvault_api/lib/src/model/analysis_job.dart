//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/analysis_status.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'analysis_job.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AnalysisJob {
  /// Returns a new [AnalysisJob] instance.
  AnalysisJob({
    required this.id,

    required this.pipeline,

    required this.status,

    required this.attempts,

    required this.error,

    required this.createdAt,

    required this.startedAt,

    required this.finishedAt,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'pipeline', required: true, includeIfNull: false)
  final String pipeline;

  @JsonKey(name: r'status', required: true, includeIfNull: false)
  final AnalysisStatus status;

  @JsonKey(name: r'attempts', required: true, includeIfNull: false)
  final int attempts;

  @JsonKey(name: r'error', required: true, includeIfNull: true)
  final String? error;

  @JsonKey(name: r'createdAt', required: true, includeIfNull: false)
  final DateTime createdAt;

  @JsonKey(name: r'startedAt', required: true, includeIfNull: true)
  final DateTime? startedAt;

  @JsonKey(name: r'finishedAt', required: true, includeIfNull: true)
  final DateTime? finishedAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AnalysisJob &&
          other.id == id &&
          other.pipeline == pipeline &&
          other.status == status &&
          other.attempts == attempts &&
          other.error == error &&
          other.createdAt == createdAt &&
          other.startedAt == startedAt &&
          other.finishedAt == finishedAt;

  @override
  int get hashCode =>
      id.hashCode +
      pipeline.hashCode +
      status.hashCode +
      attempts.hashCode +
      (error == null ? 0 : error.hashCode) +
      createdAt.hashCode +
      (startedAt == null ? 0 : startedAt.hashCode) +
      (finishedAt == null ? 0 : finishedAt.hashCode);

  factory AnalysisJob.fromJson(Map<String, dynamic> json) =>
      _$AnalysisJobFromJson(json);

  Map<String, dynamic> toJson() => _$AnalysisJobToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
