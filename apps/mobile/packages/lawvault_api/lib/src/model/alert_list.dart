//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/alert_list_counts.dart';
import 'package:lawvault_api/src/model/alert.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'alert_list.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AlertList {
  /// Returns a new [AlertList] instance.
  AlertList({required this.items, required this.counts});

  @JsonKey(name: r'items', required: true, includeIfNull: false)
  final List<Alert> items;

  @JsonKey(name: r'counts', required: true, includeIfNull: false)
  final AlertListCounts counts;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AlertList && other.items == items && other.counts == counts;

  @override
  int get hashCode => items.hashCode + counts.hashCode;

  factory AlertList.fromJson(Map<String, dynamic> json) =>
      _$AlertListFromJson(json);

  Map<String, dynamic> toJson() => _$AlertListToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
