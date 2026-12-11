//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'alert_list_counts.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AlertListCounts {
  /// Returns a new [AlertListCounts] instance.
  AlertListCounts({required this.open, required this.openHigh});

  @JsonKey(name: r'open', required: true, includeIfNull: false)
  final int open;

  /// Open alerts of severity HIGH or CRITICAL.
  @JsonKey(name: r'openHigh', required: true, includeIfNull: false)
  final int openHigh;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AlertListCounts &&
          other.open == open &&
          other.openHigh == openHigh;

  @override
  int get hashCode => open.hashCode + openHigh.hashCode;

  factory AlertListCounts.fromJson(Map<String, dynamic> json) =>
      _$AlertListCountsFromJson(json);

  Map<String, dynamic> toJson() => _$AlertListCountsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
