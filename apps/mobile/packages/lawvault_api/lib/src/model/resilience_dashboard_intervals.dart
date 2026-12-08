//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'resilience_dashboard_intervals.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ResilienceDashboardIntervals {
  /// Returns a new [ResilienceDashboardIntervals] instance.
  ResilienceDashboardIntervals({
    required this.availabilitySeconds,

    required this.integritySeconds,
  });

  @JsonKey(name: r'availabilitySeconds', required: true, includeIfNull: false)
  final int availabilitySeconds;

  @JsonKey(name: r'integritySeconds', required: true, includeIfNull: false)
  final int integritySeconds;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ResilienceDashboardIntervals &&
          other.availabilitySeconds == availabilitySeconds &&
          other.integritySeconds == integritySeconds;

  @override
  int get hashCode => availabilitySeconds.hashCode + integritySeconds.hashCode;

  factory ResilienceDashboardIntervals.fromJson(Map<String, dynamic> json) =>
      _$ResilienceDashboardIntervalsFromJson(json);

  Map<String, dynamic> toJson() => _$ResilienceDashboardIntervalsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
