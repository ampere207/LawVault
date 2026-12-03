//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/correlation_suggestion.dart';
import 'package:lawvault_api/src/model/correlation_list_counts.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'correlation_list.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CorrelationList {
  /// Returns a new [CorrelationList] instance.
  CorrelationList({
    required this.items,

    required this.modelVersion,

    required this.counts,
  });

  @JsonKey(name: r'items', required: true, includeIfNull: false)
  final List<CorrelationSuggestion> items;

  @JsonKey(name: r'modelVersion', required: true, includeIfNull: true)
  final String? modelVersion;

  @JsonKey(name: r'counts', required: true, includeIfNull: false)
  final CorrelationListCounts counts;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CorrelationList &&
          other.items == items &&
          other.modelVersion == modelVersion &&
          other.counts == counts;

  @override
  int get hashCode =>
      items.hashCode +
      (modelVersion == null ? 0 : modelVersion.hashCode) +
      counts.hashCode;

  factory CorrelationList.fromJson(Map<String, dynamic> json) =>
      _$CorrelationListFromJson(json);

  Map<String, dynamic> toJson() => _$CorrelationListToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
