//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/copilot_stream_event_one_of1.dart';
import 'package:lawvault_api/src/model/copilot_stream_event_one_of2.dart';
import 'package:lawvault_api/src/model/copilot_stream_event_one_of.dart';
import 'package:lawvault_api/src/model/copilot_message.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'copilot_stream_event.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CopilotStreamEvent {
  /// Returns a new [CopilotStreamEvent] instance.
  CopilotStreamEvent({
    required this.type,

    required this.stage,

    required this.message,

    required this.code,

    required this.title,
  });

  @JsonKey(name: r'type', required: true, includeIfNull: false)
  final CopilotStreamEventTypeEnum type;

  @JsonKey(name: r'stage', required: true, includeIfNull: false)
  final CopilotStreamEventStageEnum stage;

  @JsonKey(name: r'message', required: true, includeIfNull: false)
  final CopilotMessage message;

  @JsonKey(name: r'code', required: true, includeIfNull: false)
  final String code;

  @JsonKey(name: r'title', required: true, includeIfNull: false)
  final String title;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CopilotStreamEvent &&
          other.type == type &&
          other.stage == stage &&
          other.message == message &&
          other.code == code &&
          other.title == title;

  @override
  int get hashCode =>
      type.hashCode +
      stage.hashCode +
      message.hashCode +
      code.hashCode +
      title.hashCode;

  factory CopilotStreamEvent.fromJson(Map<String, dynamic> json) =>
      _$CopilotStreamEventFromJson(json);

  Map<String, dynamic> toJson() => _$CopilotStreamEventToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum CopilotStreamEventTypeEnum {
  @JsonValue(r'status')
  status(r'status'),
  @JsonValue(r'answer')
  answer(r'answer'),
  @JsonValue(r'error')
  error(r'error');

  const CopilotStreamEventTypeEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

enum CopilotStreamEventStageEnum {
  @JsonValue(r'RETRIEVING')
  RETRIEVING(r'RETRIEVING'),
  @JsonValue(r'GENERATING')
  GENERATING(r'GENERATING'),
  @JsonValue(r'VERIFYING')
  VERIFYING(r'VERIFYING');

  const CopilotStreamEventStageEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
