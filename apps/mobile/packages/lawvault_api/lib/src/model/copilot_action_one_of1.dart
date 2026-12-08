//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'copilot_action_one_of1.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CopilotActionOneOf1 {
  /// Returns a new [CopilotActionOneOf1] instance.
  CopilotActionOneOf1({
    required this.kind,

    required this.label,

    required this.correlationId,

    required this.ref,
  });

  @JsonKey(name: r'kind', required: true, includeIfNull: false)
  final CopilotActionOneOf1KindEnum kind;

  @JsonKey(name: r'label', required: true, includeIfNull: false)
  final String label;

  @JsonKey(name: r'correlationId', required: true, includeIfNull: false)
  final String correlationId;

  @JsonKey(name: r'ref', required: true, includeIfNull: false)
  final String ref;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CopilotActionOneOf1 &&
          other.kind == kind &&
          other.label == label &&
          other.correlationId == correlationId &&
          other.ref == ref;

  @override
  int get hashCode =>
      kind.hashCode + label.hashCode + correlationId.hashCode + ref.hashCode;

  factory CopilotActionOneOf1.fromJson(Map<String, dynamic> json) =>
      _$CopilotActionOneOf1FromJson(json);

  Map<String, dynamic> toJson() => _$CopilotActionOneOf1ToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum CopilotActionOneOf1KindEnum {
  @JsonValue(r'REVIEW_CORRELATION')
  REVIEW_CORRELATION(r'REVIEW_CORRELATION');

  const CopilotActionOneOf1KindEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
