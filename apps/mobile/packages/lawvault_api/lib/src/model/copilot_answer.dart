//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/copilot_segment.dart';
import 'package:lawvault_api/src/model/copilot_action.dart';
import 'package:lawvault_api/src/model/copilot_citation.dart';
import 'package:lawvault_api/src/model/copilot_intent.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'copilot_answer.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CopilotAnswer {
  /// Returns a new [CopilotAnswer] instance.
  CopilotAnswer({
    required this.intent,

    required this.segments,

    required this.citations,

    required this.actions,

    required this.notFound,

    required this.legal,

    required this.engine,

    required this.model,

    required this.external_,

    required this.dropped,

    required this.latencyMs,
  });

  @JsonKey(name: r'intent', required: true, includeIfNull: false)
  final CopilotIntent intent;

  @JsonKey(name: r'segments', required: true, includeIfNull: false)
  final List<CopilotSegment> segments;

  @JsonKey(name: r'citations', required: true, includeIfNull: false)
  final List<CopilotCitation> citations;

  @JsonKey(name: r'actions', required: true, includeIfNull: false)
  final List<CopilotAction> actions;

  /// Nothing in the permitted records supports an answer (\"Not found in available records\").
  @JsonKey(name: r'notFound', required: true, includeIfNull: false)
  final bool notFound;

  /// Legal-reference answer: show the counsel banner.
  @JsonKey(name: r'legal', required: true, includeIfNull: false)
  final bool legal;

  /// OLLAMA local model · ANTHROPIC external (redacted input) · EXTRACTIVE no model, quotes records.
  @JsonKey(name: r'engine', required: true, includeIfNull: false)
  final CopilotAnswerEngineEnum engine;

  @JsonKey(name: r'model', required: true, includeIfNull: false)
  final String model;

  /// Text left this machine (redacted). Show the \"External AI\" indicator.
  @JsonKey(name: r'external', required: true, includeIfNull: false)
  final bool external_;

  /// Sentences removed by post-verification (unknown or missing citation).
  @JsonKey(name: r'dropped', required: true, includeIfNull: false)
  final int dropped;

  @JsonKey(name: r'latencyMs', required: true, includeIfNull: false)
  final int latencyMs;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CopilotAnswer &&
          other.intent == intent &&
          other.segments == segments &&
          other.citations == citations &&
          other.actions == actions &&
          other.notFound == notFound &&
          other.legal == legal &&
          other.engine == engine &&
          other.model == model &&
          other.external_ == external_ &&
          other.dropped == dropped &&
          other.latencyMs == latencyMs;

  @override
  int get hashCode =>
      intent.hashCode +
      segments.hashCode +
      citations.hashCode +
      actions.hashCode +
      notFound.hashCode +
      legal.hashCode +
      engine.hashCode +
      model.hashCode +
      external_.hashCode +
      dropped.hashCode +
      latencyMs.hashCode;

  factory CopilotAnswer.fromJson(Map<String, dynamic> json) =>
      _$CopilotAnswerFromJson(json);

  Map<String, dynamic> toJson() => _$CopilotAnswerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

/// OLLAMA local model · ANTHROPIC external (redacted input) · EXTRACTIVE no model, quotes records.
enum CopilotAnswerEngineEnum {
  @JsonValue(r'OLLAMA')
  OLLAMA(r'OLLAMA'),
  @JsonValue(r'ANTHROPIC')
  ANTHROPIC(r'ANTHROPIC'),
  @JsonValue(r'EXTRACTIVE')
  EXTRACTIVE(r'EXTRACTIVE');

  const CopilotAnswerEngineEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
