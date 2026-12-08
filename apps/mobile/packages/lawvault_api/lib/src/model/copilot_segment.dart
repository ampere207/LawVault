//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/copilot_truth.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'copilot_segment.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CopilotSegment {
  /// Returns a new [CopilotSegment] instance.
  CopilotSegment({
    required this.text,

    required this.truth,

    required this.citations,
  });

  @JsonKey(name: r'text', required: true, includeIfNull: false)
  final String text;

  @JsonKey(name: r'truth', required: true, includeIfNull: false)
  final CopilotTruth truth;

  /// Refs from `citations` that support this sentence.
  @JsonKey(name: r'citations', required: true, includeIfNull: false)
  final List<String> citations;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CopilotSegment &&
          other.text == text &&
          other.truth == truth &&
          other.citations == citations;

  @override
  int get hashCode => text.hashCode + truth.hashCode + citations.hashCode;

  factory CopilotSegment.fromJson(Map<String, dynamic> json) =>
      _$CopilotSegmentFromJson(json);

  Map<String, dynamic> toJson() => _$CopilotSegmentToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
