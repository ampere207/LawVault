//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/anomaly_evidence.dart';
import 'package:lawvault_api/src/model/anomaly_status.dart';
import 'package:lawvault_api/src/model/anomaly_kind.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'anomaly.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Anomaly {
  /// Returns a new [Anomaly] instance.
  Anomaly({
    required this.id,

    required this.caseId,

    required this.evidence,

    required this.kind,

    required this.rule,

    required this.score,

    required this.summary,

    required this.details,

    required this.limitations,

    required this.engine,

    required this.modelVersion,

    required this.jobId,

    required this.status,

    required this.reviewNote,

    required this.reviewedBy,

    required this.reviewedAt,

    required this.createdAt,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'caseId', required: true, includeIfNull: true)
  final String? caseId;

  @JsonKey(name: r'evidence', required: true, includeIfNull: true)
  final AnomalyEvidence? evidence;

  @JsonKey(name: r'kind', required: true, includeIfNull: false)
  final AnomalyKind kind;

  @JsonKey(name: r'rule', required: true, includeIfNull: false)
  final String rule;

  /// Strength of the signal in [0, 1]; not a probability of tampering.
  @JsonKey(name: r'score', required: true, includeIfNull: false)
  final num score;

  /// Plain wording of what was flagged for review.
  @JsonKey(name: r'summary', required: true, includeIfNull: false)
  final String summary;

  @JsonKey(name: r'details', required: true, includeIfNull: false)
  final Map<String, Object?> details;

  @JsonKey(name: r'limitations', required: true, includeIfNull: false)
  final String limitations;

  @JsonKey(name: r'engine', required: true, includeIfNull: false)
  final String engine;

  @JsonKey(name: r'modelVersion', required: true, includeIfNull: false)
  final String modelVersion;

  @JsonKey(name: r'jobId', required: true, includeIfNull: true)
  final String? jobId;

  @JsonKey(name: r'status', required: true, includeIfNull: false)
  final AnomalyStatus status;

  @JsonKey(name: r'reviewNote', required: true, includeIfNull: true)
  final String? reviewNote;

  @JsonKey(name: r'reviewedBy', required: true, includeIfNull: true)
  final String? reviewedBy;

  @JsonKey(name: r'reviewedAt', required: true, includeIfNull: true)
  final DateTime? reviewedAt;

  @JsonKey(name: r'createdAt', required: true, includeIfNull: false)
  final DateTime createdAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Anomaly &&
          other.id == id &&
          other.caseId == caseId &&
          other.evidence == evidence &&
          other.kind == kind &&
          other.rule == rule &&
          other.score == score &&
          other.summary == summary &&
          other.details == details &&
          other.limitations == limitations &&
          other.engine == engine &&
          other.modelVersion == modelVersion &&
          other.jobId == jobId &&
          other.status == status &&
          other.reviewNote == reviewNote &&
          other.reviewedBy == reviewedBy &&
          other.reviewedAt == reviewedAt &&
          other.createdAt == createdAt;

  @override
  int get hashCode =>
      id.hashCode +
      (caseId == null ? 0 : caseId.hashCode) +
      (evidence == null ? 0 : evidence.hashCode) +
      kind.hashCode +
      rule.hashCode +
      score.hashCode +
      summary.hashCode +
      details.hashCode +
      limitations.hashCode +
      engine.hashCode +
      modelVersion.hashCode +
      (jobId == null ? 0 : jobId.hashCode) +
      status.hashCode +
      (reviewNote == null ? 0 : reviewNote.hashCode) +
      (reviewedBy == null ? 0 : reviewedBy.hashCode) +
      (reviewedAt == null ? 0 : reviewedAt.hashCode) +
      createdAt.hashCode;

  factory Anomaly.fromJson(Map<String, dynamic> json) =>
      _$AnomalyFromJson(json);

  Map<String, dynamic> toJson() => _$AnomalyToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
