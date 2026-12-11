//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'insider_run_result.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class InsiderRunResult {
  /// Returns a new [InsiderRunResult] instance.
  InsiderRunResult({
    required this.from,

    required this.to,

    required this.scored,

    required this.flagged,

    required this.alertsRaised,

    required this.denyBursts,

    required this.engine,

    required this.modelVersion,

    required this.threshold,
  });

  /// First IST day scored (YYYY-MM-DD).
  @JsonKey(name: r'from', required: true, includeIfNull: false)
  final String from;

  /// Last IST day scored.
  @JsonKey(name: r'to', required: true, includeIfNull: false)
  final String to;

  /// User-days scored.
  @JsonKey(name: r'scored', required: true, includeIfNull: false)
  final int scored;

  /// User-days above the threshold (flagged for review).
  @JsonKey(name: r'flagged', required: true, includeIfNull: false)
  final int flagged;

  @JsonKey(name: r'alertsRaised', required: true, includeIfNull: false)
  final int alertsRaised;

  /// New \"≥ 5 denied requests in 10 minutes\" alerts.
  @JsonKey(name: r'denyBursts', required: true, includeIfNull: false)
  final int denyBursts;

  @JsonKey(name: r'engine', required: true, includeIfNull: false)
  final String engine;

  @JsonKey(name: r'modelVersion', required: true, includeIfNull: false)
  final String modelVersion;

  @JsonKey(name: r'threshold', required: true, includeIfNull: false)
  final num threshold;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is InsiderRunResult &&
          other.from == from &&
          other.to == to &&
          other.scored == scored &&
          other.flagged == flagged &&
          other.alertsRaised == alertsRaised &&
          other.denyBursts == denyBursts &&
          other.engine == engine &&
          other.modelVersion == modelVersion &&
          other.threshold == threshold;

  @override
  int get hashCode =>
      from.hashCode +
      to.hashCode +
      scored.hashCode +
      flagged.hashCode +
      alertsRaised.hashCode +
      denyBursts.hashCode +
      engine.hashCode +
      modelVersion.hashCode +
      threshold.hashCode;

  factory InsiderRunResult.fromJson(Map<String, dynamic> json) =>
      _$InsiderRunResultFromJson(json);

  Map<String, dynamic> toJson() => _$InsiderRunResultToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
