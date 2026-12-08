//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/resilience_scan.dart';
import 'package:lawvault_api/src/model/resilience_dashboard_intervals.dart';
import 'package:lawvault_api/src/model/resilience_dashboard_grid_inner.dart';
import 'package:lawvault_api/src/model/stored_copy.dart';
import 'package:lawvault_api/src/model/recovery.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'resilience_dashboard.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ResilienceDashboard {
  /// Returns a new [ResilienceDashboard] instance.
  ResilienceDashboard({
    required this.grid,

    required this.lastAvailabilityScan,

    required this.lastIntegrityScan,

    required this.intervals,

    required this.problems,

    required this.recoveries,
  });

  /// Live copies per backend and state (quarantined copies are not counted).
  @JsonKey(name: r'grid', required: true, includeIfNull: false)
  final List<ResilienceDashboardGridInner> grid;

  @JsonKey(name: r'lastAvailabilityScan', required: true, includeIfNull: true)
  final ResilienceScan? lastAvailabilityScan;

  @JsonKey(name: r'lastIntegrityScan', required: true, includeIfNull: true)
  final ResilienceScan? lastIntegrityScan;

  @JsonKey(name: r'intervals', required: true, includeIfNull: false)
  final ResilienceDashboardIntervals intervals;

  /// Copies not HEALTHY, oldest detection first.
  @JsonKey(name: r'problems', required: true, includeIfNull: false)
  final List<StoredCopy> problems;

  @JsonKey(name: r'recoveries', required: true, includeIfNull: false)
  final List<Recovery> recoveries;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ResilienceDashboard &&
          other.grid == grid &&
          other.lastAvailabilityScan == lastAvailabilityScan &&
          other.lastIntegrityScan == lastIntegrityScan &&
          other.intervals == intervals &&
          other.problems == problems &&
          other.recoveries == recoveries;

  @override
  int get hashCode =>
      grid.hashCode +
      (lastAvailabilityScan == null ? 0 : lastAvailabilityScan.hashCode) +
      (lastIntegrityScan == null ? 0 : lastIntegrityScan.hashCode) +
      intervals.hashCode +
      problems.hashCode +
      recoveries.hashCode;

  factory ResilienceDashboard.fromJson(Map<String, dynamic> json) =>
      _$ResilienceDashboardFromJson(json);

  Map<String, dynamic> toJson() => _$ResilienceDashboardToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
