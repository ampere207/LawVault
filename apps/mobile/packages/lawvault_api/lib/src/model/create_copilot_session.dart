//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'create_copilot_session.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CreateCopilotSession {
  /// Returns a new [CreateCopilotSession] instance.
  CreateCopilotSession({required this.caseId});

  @JsonKey(name: r'caseId', required: true, includeIfNull: false)
  final String caseId;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CreateCopilotSession && other.caseId == caseId;

  @override
  int get hashCode => caseId.hashCode;

  factory CreateCopilotSession.fromJson(Map<String, dynamic> json) =>
      _$CreateCopilotSessionFromJson(json);

  Map<String, dynamic> toJson() => _$CreateCopilotSessionToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
