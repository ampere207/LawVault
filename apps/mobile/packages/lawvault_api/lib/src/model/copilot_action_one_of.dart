//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'copilot_action_one_of.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CopilotActionOneOf {
  /// Returns a new [CopilotActionOneOf] instance.
  CopilotActionOneOf({
    required this.kind,

    required this.label,

    required this.evidenceId,

    required this.ref,
  });

  @JsonKey(name: r'kind', required: true, includeIfNull: false)
  final CopilotActionOneOfKindEnum kind;

  @JsonKey(name: r'label', required: true, includeIfNull: false)
  final String label;

  @JsonKey(name: r'evidenceId', required: true, includeIfNull: false)
  final String evidenceId;

  @JsonKey(name: r'ref', required: true, includeIfNull: false)
  final String ref;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CopilotActionOneOf &&
          other.kind == kind &&
          other.label == label &&
          other.evidenceId == evidenceId &&
          other.ref == ref;

  @override
  int get hashCode =>
      kind.hashCode + label.hashCode + evidenceId.hashCode + ref.hashCode;

  factory CopilotActionOneOf.fromJson(Map<String, dynamic> json) =>
      _$CopilotActionOneOfFromJson(json);

  Map<String, dynamic> toJson() => _$CopilotActionOneOfToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum CopilotActionOneOfKindEnum {
  @JsonValue(r'OPEN_EVIDENCE')
  OPEN_EVIDENCE(r'OPEN_EVIDENCE');

  const CopilotActionOneOfKindEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
