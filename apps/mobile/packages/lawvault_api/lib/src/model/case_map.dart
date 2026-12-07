//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/case_map_no_location_inner.dart';
import 'package:lawvault_api/src/model/map_conflict.dart';
import 'package:lawvault_api/src/model/map_point.dart';
import 'package:lawvault_api/src/model/task.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'case_map.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CaseMap {
  /// Returns a new [CaseMap] instance.
  CaseMap({
    required this.points,

    required this.noLocation,

    required this.tasks,

    required this.conflicts,
  });

  @JsonKey(name: r'points', required: true, includeIfNull: false)
  final List<MapPoint> points;

  /// Items with no recorded location: listed, never placed on the map by guesswork.
  @JsonKey(name: r'noLocation', required: true, includeIfNull: false)
  final List<CaseMapNoLocationInner> noLocation;

  @JsonKey(name: r'tasks', required: true, includeIfNull: false)
  final List<Task> tasks;

  @JsonKey(name: r'conflicts', required: true, includeIfNull: false)
  final List<MapConflict> conflicts;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CaseMap &&
          other.points == points &&
          other.noLocation == noLocation &&
          other.tasks == tasks &&
          other.conflicts == conflicts;

  @override
  int get hashCode =>
      points.hashCode +
      noLocation.hashCode +
      tasks.hashCode +
      conflicts.hashCode;

  factory CaseMap.fromJson(Map<String, dynamic> json) =>
      _$CaseMapFromJson(json);

  Map<String, dynamic> toJson() => _$CaseMapToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
