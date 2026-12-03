//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/correlation_relation.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'correlation_review.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CorrelationReview {
  /// Returns a new [CorrelationReview] instance.
  CorrelationReview({
    required this.decision,

    this.correctedRelation,

    this.note,
  });

  @JsonKey(name: r'decision', required: true, includeIfNull: false)
  final CorrelationReviewDecisionEnum decision;

  /// On REJECT: the relation the reviewer believes instead (default UNRELATED).
  @JsonKey(name: r'correctedRelation', required: false, includeIfNull: false)
  final CorrelationRelation? correctedRelation;

  @JsonKey(name: r'note', required: false, includeIfNull: false)
  final String? note;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CorrelationReview &&
          other.decision == decision &&
          other.correctedRelation == correctedRelation &&
          other.note == note;

  @override
  int get hashCode =>
      decision.hashCode + correctedRelation.hashCode + note.hashCode;

  factory CorrelationReview.fromJson(Map<String, dynamic> json) =>
      _$CorrelationReviewFromJson(json);

  Map<String, dynamic> toJson() => _$CorrelationReviewToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum CorrelationReviewDecisionEnum {
  @JsonValue(r'CONFIRM')
  CONFIRM(r'CONFIRM'),
  @JsonValue(r'REJECT')
  REJECT(r'REJECT'),
  @JsonValue(r'INCONCLUSIVE')
  INCONCLUSIVE(r'INCONCLUSIVE');

  const CorrelationReviewDecisionEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
