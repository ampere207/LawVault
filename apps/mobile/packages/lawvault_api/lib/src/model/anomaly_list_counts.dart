//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'anomaly_list_counts.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AnomalyListCounts {
  /// Returns a new [AnomalyListCounts] instance.
  AnomalyListCounts({required this.open, required this.reviewed});

  @JsonKey(name: r'open', required: true, includeIfNull: false)
  final int open;

  @JsonKey(name: r'reviewed', required: true, includeIfNull: false)
  final int reviewed;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AnomalyListCounts &&
          other.open == open &&
          other.reviewed == reviewed;

  @override
  int get hashCode => open.hashCode + reviewed.hashCode;

  factory AnomalyListCounts.fromJson(Map<String, dynamic> json) =>
      _$AnomalyListCountsFromJson(json);

  Map<String, dynamic> toJson() => _$AnomalyListCountsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
