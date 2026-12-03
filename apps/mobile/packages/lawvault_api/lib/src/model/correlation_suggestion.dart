//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/correlation_reason.dart';
import 'package:lawvault_api/src/model/correlation_item.dart';
import 'package:lawvault_api/src/model/correlation_relation.dart';
import 'package:lawvault_api/src/model/suggestion_status.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'correlation_suggestion.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CorrelationSuggestion {
  /// Returns a new [CorrelationSuggestion] instance.
  CorrelationSuggestion({
    required this.id,

    required this.caseId,

    required this.a,

    required this.b,

    required this.relation,

    required this.confidence,

    required this.probs,

    required this.uncertainty,

    required this.reasons,

    required this.engine,

    required this.modelVersion,

    required this.status,

    required this.reviewLabel,

    required this.reviewNote,

    required this.reviewedBy,

    required this.reviewedAt,

    required this.createdAt,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'caseId', required: true, includeIfNull: false)
  final String caseId;

  @JsonKey(name: r'a', required: true, includeIfNull: false)
  final CorrelationItem a;

  @JsonKey(name: r'b', required: true, includeIfNull: false)
  final CorrelationItem b;

  /// Suggested relation — a suggestion to review, never proof.
  @JsonKey(name: r'relation', required: true, includeIfNull: false)
  final CorrelationRelation relation;

  @JsonKey(name: r'confidence', required: true, includeIfNull: false)
  final num confidence;

  @JsonKey(name: r'probs', required: true, includeIfNull: false)
  final Map<String, num> probs;

  @JsonKey(name: r'uncertainty', required: true, includeIfNull: false)
  final num uncertainty;

  @JsonKey(name: r'reasons', required: true, includeIfNull: false)
  final List<CorrelationReason> reasons;

  @JsonKey(name: r'engine', required: true, includeIfNull: false)
  final String engine;

  @JsonKey(name: r'modelVersion', required: true, includeIfNull: false)
  final String modelVersion;

  @JsonKey(name: r'status', required: true, includeIfNull: false)
  final SuggestionStatus status;

  @JsonKey(name: r'reviewLabel', required: true, includeIfNull: true)
  final CorrelationRelation? reviewLabel;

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
      other is CorrelationSuggestion &&
          other.id == id &&
          other.caseId == caseId &&
          other.a == a &&
          other.b == b &&
          other.relation == relation &&
          other.confidence == confidence &&
          other.probs == probs &&
          other.uncertainty == uncertainty &&
          other.reasons == reasons &&
          other.engine == engine &&
          other.modelVersion == modelVersion &&
          other.status == status &&
          other.reviewLabel == reviewLabel &&
          other.reviewNote == reviewNote &&
          other.reviewedBy == reviewedBy &&
          other.reviewedAt == reviewedAt &&
          other.createdAt == createdAt;

  @override
  int get hashCode =>
      id.hashCode +
      caseId.hashCode +
      a.hashCode +
      b.hashCode +
      relation.hashCode +
      confidence.hashCode +
      probs.hashCode +
      uncertainty.hashCode +
      reasons.hashCode +
      engine.hashCode +
      modelVersion.hashCode +
      status.hashCode +
      (reviewLabel == null ? 0 : reviewLabel.hashCode) +
      (reviewNote == null ? 0 : reviewNote.hashCode) +
      (reviewedBy == null ? 0 : reviewedBy.hashCode) +
      (reviewedAt == null ? 0 : reviewedAt.hashCode) +
      createdAt.hashCode;

  factory CorrelationSuggestion.fromJson(Map<String, dynamic> json) =>
      _$CorrelationSuggestionFromJson(json);

  Map<String, dynamic> toJson() => _$CorrelationSuggestionToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
