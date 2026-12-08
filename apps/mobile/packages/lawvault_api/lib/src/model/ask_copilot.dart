//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'ask_copilot.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AskCopilot {
  /// Returns a new [AskCopilot] instance.
  AskCopilot({required this.question});

  @JsonKey(name: r'question', required: true, includeIfNull: false)
  final String question;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AskCopilot && other.question == question;

  @override
  int get hashCode => question.hashCode;

  factory AskCopilot.fromJson(Map<String, dynamic> json) =>
      _$AskCopilotFromJson(json);

  Map<String, dynamic> toJson() => _$AskCopilotToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
