//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'map_conflict.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MapConflict {
  /// Returns a new [MapConflict] instance.
  MapConflict({
    required this.kind,

    required this.evidenceIds,

    required this.summary,

    required this.distanceM,

    required this.seconds,

    required this.anomalyId,
  });

  @JsonKey(name: r'kind', required: true, includeIfNull: false)
  final MapConflictKindEnum kind;

  @JsonKey(name: r'evidenceIds', required: true, includeIfNull: false)
  final List<String> evidenceIds;

  /// Flagged for review; positions are never corrected automatically.
  @JsonKey(name: r'summary', required: true, includeIfNull: false)
  final String summary;

  @JsonKey(name: r'distanceM', required: true, includeIfNull: true)
  final num? distanceM;

  @JsonKey(name: r'seconds', required: true, includeIfNull: true)
  final num? seconds;

  @JsonKey(name: r'anomalyId', required: true, includeIfNull: true)
  final String? anomalyId;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MapConflict &&
          other.kind == kind &&
          other.evidenceIds == evidenceIds &&
          other.summary == summary &&
          other.distanceM == distanceM &&
          other.seconds == seconds &&
          other.anomalyId == anomalyId;

  @override
  int get hashCode =>
      kind.hashCode +
      evidenceIds.hashCode +
      summary.hashCode +
      (distanceM == null ? 0 : distanceM.hashCode) +
      (seconds == null ? 0 : seconds.hashCode) +
      (anomalyId == null ? 0 : anomalyId.hashCode);

  factory MapConflict.fromJson(Map<String, dynamic> json) =>
      _$MapConflictFromJson(json);

  Map<String, dynamic> toJson() => _$MapConflictToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum MapConflictKindEnum {
  @JsonValue(r'TRAVEL_SPEED')
  TRAVEL_SPEED(r'TRAVEL_SPEED'),
  @JsonValue(r'SCREENING_FLAG')
  SCREENING_FLAG(r'SCREENING_FLAG');

  const MapConflictKindEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
