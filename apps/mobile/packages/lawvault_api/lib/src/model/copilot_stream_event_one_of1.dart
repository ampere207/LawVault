//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/copilot_message.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'copilot_stream_event_one_of1.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CopilotStreamEventOneOf1 {
  /// Returns a new [CopilotStreamEventOneOf1] instance.
  CopilotStreamEventOneOf1({required this.type, required this.message});

  @JsonKey(name: r'type', required: true, includeIfNull: false)
  final CopilotStreamEventOneOf1TypeEnum type;

  @JsonKey(name: r'message', required: true, includeIfNull: false)
  final CopilotMessage message;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CopilotStreamEventOneOf1 &&
          other.type == type &&
          other.message == message;

  @override
  int get hashCode => type.hashCode + message.hashCode;

  factory CopilotStreamEventOneOf1.fromJson(Map<String, dynamic> json) =>
      _$CopilotStreamEventOneOf1FromJson(json);

  Map<String, dynamic> toJson() => _$CopilotStreamEventOneOf1ToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum CopilotStreamEventOneOf1TypeEnum {
  @JsonValue(r'answer')
  answer(r'answer');

  const CopilotStreamEventOneOf1TypeEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
