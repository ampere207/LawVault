//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/anomaly.dart';
import 'package:lawvault_api/src/model/anomaly_list_counts.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'anomaly_list.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AnomalyList {
  /// Returns a new [AnomalyList] instance.
  AnomalyList({required this.items, required this.counts});

  @JsonKey(name: r'items', required: true, includeIfNull: false)
  final List<Anomaly> items;

  @JsonKey(name: r'counts', required: true, includeIfNull: false)
  final AnomalyListCounts counts;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AnomalyList && other.items == items && other.counts == counts;

  @override
  int get hashCode => items.hashCode + counts.hashCode;

  factory AnomalyList.fromJson(Map<String, dynamic> json) =>
      _$AnomalyListFromJson(json);

  Map<String, dynamic> toJson() => _$AnomalyListToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
