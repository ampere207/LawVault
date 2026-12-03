//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'correlation_reason.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CorrelationReason {
  /// Returns a new [CorrelationReason] instance.
  CorrelationReason({
    required this.feature,

    required this.text,

    required this.weight,

    required this.label,
  });

  @JsonKey(name: r'feature', required: true, includeIfNull: false)
  final String feature;

  /// Plain wording, e.g. \"Δt = 4 min\" or \"No GPS on one item (missing)\".
  @JsonKey(name: r'text', required: true, includeIfNull: false)
  final String text;

  /// Signed TreeSHAP contribution toward the suggested relation (log-odds).
  @JsonKey(name: r'weight', required: true, includeIfNull: false)
  final num weight;

  /// text + weight, e.g. \"Δt = 4 min (+0.21 toward Supplementary)\".
  @JsonKey(name: r'label', required: true, includeIfNull: false)
  final String label;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CorrelationReason &&
          other.feature == feature &&
          other.text == text &&
          other.weight == weight &&
          other.label == label;

  @override
  int get hashCode =>
      feature.hashCode + text.hashCode + weight.hashCode + label.hashCode;

  factory CorrelationReason.fromJson(Map<String, dynamic> json) =>
      _$CorrelationReasonFromJson(json);

  Map<String, dynamic> toJson() => _$CorrelationReasonToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
