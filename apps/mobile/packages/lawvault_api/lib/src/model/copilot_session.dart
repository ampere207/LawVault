//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/copilot_message.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'copilot_session.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CopilotSession {
  /// Returns a new [CopilotSession] instance.
  CopilotSession({
    required this.id,

    required this.caseId,

    required this.caseCode,

    required this.createdAt,

    required this.messages,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'caseId', required: true, includeIfNull: false)
  final String caseId;

  @JsonKey(name: r'caseCode', required: true, includeIfNull: false)
  final String caseCode;

  @JsonKey(name: r'createdAt', required: true, includeIfNull: false)
  final DateTime createdAt;

  @JsonKey(name: r'messages', required: true, includeIfNull: false)
  final List<CopilotMessage> messages;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CopilotSession &&
          other.id == id &&
          other.caseId == caseId &&
          other.caseCode == caseCode &&
          other.createdAt == createdAt &&
          other.messages == messages;

  @override
  int get hashCode =>
      id.hashCode +
      caseId.hashCode +
      caseCode.hashCode +
      createdAt.hashCode +
      messages.hashCode;

  factory CopilotSession.fromJson(Map<String, dynamic> json) =>
      _$CopilotSessionFromJson(json);

  Map<String, dynamic> toJson() => _$CopilotSessionToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
