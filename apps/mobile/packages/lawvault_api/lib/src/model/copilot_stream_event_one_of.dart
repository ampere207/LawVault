//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'copilot_stream_event_one_of.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CopilotStreamEventOneOf {
  /// Returns a new [CopilotStreamEventOneOf] instance.
  CopilotStreamEventOneOf({required this.type, required this.stage});

  @JsonKey(name: r'type', required: true, includeIfNull: false)
  final CopilotStreamEventOneOfTypeEnum type;

  @JsonKey(name: r'stage', required: true, includeIfNull: false)
  final CopilotStreamEventOneOfStageEnum stage;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CopilotStreamEventOneOf &&
          other.type == type &&
          other.stage == stage;

  @override
  int get hashCode => type.hashCode + stage.hashCode;

  factory CopilotStreamEventOneOf.fromJson(Map<String, dynamic> json) =>
      _$CopilotStreamEventOneOfFromJson(json);

  Map<String, dynamic> toJson() => _$CopilotStreamEventOneOfToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum CopilotStreamEventOneOfTypeEnum {
  @JsonValue(r'status')
  status(r'status');

  const CopilotStreamEventOneOfTypeEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

enum CopilotStreamEventOneOfStageEnum {
  @JsonValue(r'RETRIEVING')
  RETRIEVING(r'RETRIEVING'),
  @JsonValue(r'GENERATING')
  GENERATING(r'GENERATING'),
  @JsonValue(r'VERIFYING')
  VERIFYING(r'VERIFYING');

  const CopilotStreamEventOneOfStageEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
