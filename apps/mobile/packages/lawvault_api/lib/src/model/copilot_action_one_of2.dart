//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'copilot_action_one_of2.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CopilotActionOneOf2 {
  /// Returns a new [CopilotActionOneOf2] instance.
  CopilotActionOneOf2({
    required this.kind,

    required this.label,

    required this.title,

    required this.instructions,

    required this.lat,

    required this.lon,

    required this.basedOn,
  });

  @JsonKey(name: r'kind', required: true, includeIfNull: false)
  final CopilotActionOneOf2KindEnum kind;

  @JsonKey(name: r'label', required: true, includeIfNull: false)
  final String label;

  @JsonKey(name: r'title', required: true, includeIfNull: false)
  final String title;

  @JsonKey(name: r'instructions', required: true, includeIfNull: true)
  final String? instructions;

  /// From the cited item, when it has a location claim.
  @JsonKey(name: r'lat', required: true, includeIfNull: true)
  final num? lat;

  @JsonKey(name: r'lon', required: true, includeIfNull: true)
  final num? lon;

  /// Ref the proposal is based on.
  @JsonKey(name: r'basedOn', required: true, includeIfNull: true)
  final String? basedOn;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CopilotActionOneOf2 &&
          other.kind == kind &&
          other.label == label &&
          other.title == title &&
          other.instructions == instructions &&
          other.lat == lat &&
          other.lon == lon &&
          other.basedOn == basedOn;

  @override
  int get hashCode =>
      kind.hashCode +
      label.hashCode +
      title.hashCode +
      (instructions == null ? 0 : instructions.hashCode) +
      (lat == null ? 0 : lat.hashCode) +
      (lon == null ? 0 : lon.hashCode) +
      (basedOn == null ? 0 : basedOn.hashCode);

  factory CopilotActionOneOf2.fromJson(Map<String, dynamic> json) =>
      _$CopilotActionOneOf2FromJson(json);

  Map<String, dynamic> toJson() => _$CopilotActionOneOf2ToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum CopilotActionOneOf2KindEnum {
  @JsonValue(r'CREATE_TASK')
  CREATE_TASK(r'CREATE_TASK');

  const CopilotActionOneOf2KindEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
