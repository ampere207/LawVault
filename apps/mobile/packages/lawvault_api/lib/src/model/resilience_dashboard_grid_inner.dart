//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'resilience_dashboard_grid_inner.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ResilienceDashboardGridInner {
  /// Returns a new [ResilienceDashboardGridInner] instance.
  ResilienceDashboardGridInner({
    required this.backend,

    required this.healthy,

    required this.unavailable,

    required this.missing,

    required this.corrupt,
  });

  @JsonKey(name: r'backend', required: true, includeIfNull: false)
  final ResilienceDashboardGridInnerBackendEnum backend;

  @JsonKey(name: r'healthy', required: true, includeIfNull: false)
  final int healthy;

  @JsonKey(name: r'unavailable', required: true, includeIfNull: false)
  final int unavailable;

  @JsonKey(name: r'missing', required: true, includeIfNull: false)
  final int missing;

  @JsonKey(name: r'corrupt', required: true, includeIfNull: false)
  final int corrupt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ResilienceDashboardGridInner &&
          other.backend == backend &&
          other.healthy == healthy &&
          other.unavailable == unavailable &&
          other.missing == missing &&
          other.corrupt == corrupt;

  @override
  int get hashCode =>
      backend.hashCode +
      healthy.hashCode +
      unavailable.hashCode +
      missing.hashCode +
      corrupt.hashCode;

  factory ResilienceDashboardGridInner.fromJson(Map<String, dynamic> json) =>
      _$ResilienceDashboardGridInnerFromJson(json);

  Map<String, dynamic> toJson() => _$ResilienceDashboardGridInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum ResilienceDashboardGridInnerBackendEnum {
  @JsonValue(r'IPFS')
  IPFS(r'IPFS'),
  @JsonValue(r'S3')
  S3(r'S3'),
  @JsonValue(r'LOCAL')
  LOCAL(r'LOCAL');

  const ResilienceDashboardGridInnerBackendEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
