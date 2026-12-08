//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/copilot_action_one_of.dart';
import 'package:lawvault_api/src/model/copilot_action_one_of1.dart';
import 'package:lawvault_api/src/model/copilot_action_one_of2.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'copilot_action.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CopilotAction {
  /// Returns a new [CopilotAction] instance.
  CopilotAction({
    required this.kind,

    required this.label,

    required this.evidenceId,

    required this.ref,

    required this.correlationId,

    required this.title,

    required this.instructions,

    required this.lat,

    required this.lon,

    required this.basedOn,
  });

  @JsonKey(name: r'kind', required: true, includeIfNull: false)
  final CopilotActionKindEnum kind;

  @JsonKey(name: r'label', required: true, includeIfNull: false)
  final String label;

  @JsonKey(name: r'evidenceId', required: true, includeIfNull: false)
  final String evidenceId;

  @JsonKey(name: r'ref', required: true, includeIfNull: false)
  final String ref;

  @JsonKey(name: r'correlationId', required: true, includeIfNull: false)
  final String correlationId;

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
      other is CopilotAction &&
          other.kind == kind &&
          other.label == label &&
          other.evidenceId == evidenceId &&
          other.ref == ref &&
          other.correlationId == correlationId &&
          other.title == title &&
          other.instructions == instructions &&
          other.lat == lat &&
          other.lon == lon &&
          other.basedOn == basedOn;

  @override
  int get hashCode =>
      kind.hashCode +
      label.hashCode +
      evidenceId.hashCode +
      ref.hashCode +
      correlationId.hashCode +
      title.hashCode +
      (instructions == null ? 0 : instructions.hashCode) +
      (lat == null ? 0 : lat.hashCode) +
      (lon == null ? 0 : lon.hashCode) +
      (basedOn == null ? 0 : basedOn.hashCode);

  factory CopilotAction.fromJson(Map<String, dynamic> json) =>
      _$CopilotActionFromJson(json);

  Map<String, dynamic> toJson() => _$CopilotActionToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum CopilotActionKindEnum {
  @JsonValue(r'CREATE_TASK')
  CREATE_TASK(r'CREATE_TASK');

  const CopilotActionKindEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
