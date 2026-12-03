//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'anomaly_review.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AnomalyReview {
  /// Returns a new [AnomalyReview] instance.
  AnomalyReview({required this.decision, required this.note});

  /// DISMISS: explained / not a concern; ESCALATE: needs an expert examination; CONFIRM: the reviewer confirms the inconsistency is real (not that the evidence is fake).
  @JsonKey(name: r'decision', required: true, includeIfNull: false)
  final AnomalyReviewDecisionEnum decision;

  /// Why — kept with the decision.
  @JsonKey(name: r'note', required: true, includeIfNull: false)
  final String note;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AnomalyReview &&
          other.decision == decision &&
          other.note == note;

  @override
  int get hashCode => decision.hashCode + note.hashCode;

  factory AnomalyReview.fromJson(Map<String, dynamic> json) =>
      _$AnomalyReviewFromJson(json);

  Map<String, dynamic> toJson() => _$AnomalyReviewToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

/// DISMISS: explained / not a concern; ESCALATE: needs an expert examination; CONFIRM: the reviewer confirms the inconsistency is real (not that the evidence is fake).
enum AnomalyReviewDecisionEnum {
  @JsonValue(r'DISMISS')
  DISMISS(r'DISMISS'),
  @JsonValue(r'ESCALATE')
  ESCALATE(r'ESCALATE'),
  @JsonValue(r'CONFIRM')
  CONFIRM(r'CONFIRM');

  const AnomalyReviewDecisionEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
