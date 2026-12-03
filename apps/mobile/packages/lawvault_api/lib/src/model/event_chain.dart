//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/chain_step.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'event_chain.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class EventChain {
  /// Returns a new [EventChain] instance.
  EventChain({
    required this.id,

    required this.community,

    required this.label,

    required this.start,

    required this.end,

    required this.confidence,

    required this.untimed,

    required this.steps,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'community', required: true, includeIfNull: false)
  final int community;

  @JsonKey(name: r'label', required: true, includeIfNull: false)
  final String label;

  @JsonKey(name: r'start', required: true, includeIfNull: true)
  final String? start;

  @JsonKey(name: r'end', required: true, includeIfNull: true)
  final String? end;

  @JsonKey(name: r'confidence', required: true, includeIfNull: false)
  final num confidence;

  @JsonKey(name: r'untimed', required: true, includeIfNull: false)
  final List<String> untimed;

  @JsonKey(name: r'steps', required: true, includeIfNull: false)
  final List<ChainStep> steps;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EventChain &&
          other.id == id &&
          other.community == community &&
          other.label == label &&
          other.start == start &&
          other.end == end &&
          other.confidence == confidence &&
          other.untimed == untimed &&
          other.steps == steps;

  @override
  int get hashCode =>
      id.hashCode +
      community.hashCode +
      label.hashCode +
      (start == null ? 0 : start.hashCode) +
      (end == null ? 0 : end.hashCode) +
      confidence.hashCode +
      untimed.hashCode +
      steps.hashCode;

  factory EventChain.fromJson(Map<String, dynamic> json) =>
      _$EventChainFromJson(json);

  Map<String, dynamic> toJson() => _$EventChainToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
