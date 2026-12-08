//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/copilot_answer.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'copilot_message.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CopilotMessage {
  /// Returns a new [CopilotMessage] instance.
  CopilotMessage({
    required this.id,

    required this.role,

    required this.text,

    required this.answer,

    required this.createdAt,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'role', required: true, includeIfNull: false)
  final CopilotMessageRoleEnum role;

  /// The question (USER messages).
  @JsonKey(name: r'text', required: true, includeIfNull: true)
  final String? text;

  @JsonKey(name: r'answer', required: true, includeIfNull: true)
  final CopilotAnswer? answer;

  @JsonKey(name: r'createdAt', required: true, includeIfNull: false)
  final DateTime createdAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CopilotMessage &&
          other.id == id &&
          other.role == role &&
          other.text == text &&
          other.answer == answer &&
          other.createdAt == createdAt;

  @override
  int get hashCode =>
      id.hashCode +
      role.hashCode +
      (text == null ? 0 : text.hashCode) +
      (answer == null ? 0 : answer.hashCode) +
      createdAt.hashCode;

  factory CopilotMessage.fromJson(Map<String, dynamic> json) =>
      _$CopilotMessageFromJson(json);

  Map<String, dynamic> toJson() => _$CopilotMessageToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum CopilotMessageRoleEnum {
  @JsonValue(r'USER')
  USER(r'USER'),
  @JsonValue(r'ASSISTANT')
  ASSISTANT(r'ASSISTANT');

  const CopilotMessageRoleEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
