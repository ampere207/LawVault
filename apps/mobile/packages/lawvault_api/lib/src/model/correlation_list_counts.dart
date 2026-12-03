//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'correlation_list_counts.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CorrelationListCounts {
  /// Returns a new [CorrelationListCounts] instance.
  CorrelationListCounts({
    required this.suggested,

    required this.uncertain,

    required this.reviewed,
  });

  @JsonKey(name: r'suggested', required: true, includeIfNull: false)
  final int suggested;

  @JsonKey(name: r'uncertain', required: true, includeIfNull: false)
  final int uncertain;

  @JsonKey(name: r'reviewed', required: true, includeIfNull: false)
  final int reviewed;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CorrelationListCounts &&
          other.suggested == suggested &&
          other.uncertain == uncertain &&
          other.reviewed == reviewed;

  @override
  int get hashCode =>
      suggested.hashCode + uncertain.hashCode + reviewed.hashCode;

  factory CorrelationListCounts.fromJson(Map<String, dynamic> json) =>
      _$CorrelationListCountsFromJson(json);

  Map<String, dynamic> toJson() => _$CorrelationListCountsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
