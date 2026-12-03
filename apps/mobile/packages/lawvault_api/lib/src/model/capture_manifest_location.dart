//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/capture_manifest_location_any_of.dart';
import 'package:lawvault_api/src/model/capture_manifest_location_any_of1.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'capture_manifest_location.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CaptureManifestLocation {
  /// Returns a new [CaptureManifestLocation] instance.
  CaptureManifestLocation({
    required this.lat,

    required this.lon,

    required this.accuracyM,

    required this.source_,

    required this.fixAgeSec,
  });

  // minimum: -90
  // maximum: 90
  @JsonKey(name: r'lat', required: true, includeIfNull: false)
  final num lat;

  // minimum: -180
  // maximum: 180
  @JsonKey(name: r'lon', required: true, includeIfNull: false)
  final num lon;

  // minimum: 0
  @JsonKey(name: r'accuracyM', required: true, includeIfNull: false)
  final num accuracyM;

  @JsonKey(name: r'source', required: true, includeIfNull: false)
  final CaptureManifestLocationSource_Enum source_;

  // minimum: 0
  @JsonKey(name: r'fixAgeSec', required: true, includeIfNull: false)
  final int fixAgeSec;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CaptureManifestLocation &&
          other.lat == lat &&
          other.lon == lon &&
          other.accuracyM == accuracyM &&
          other.source_ == source_ &&
          other.fixAgeSec == fixAgeSec;

  @override
  int get hashCode =>
      lat.hashCode +
      lon.hashCode +
      accuracyM.hashCode +
      source_.hashCode +
      fixAgeSec.hashCode;

  factory CaptureManifestLocation.fromJson(Map<String, dynamic> json) =>
      _$CaptureManifestLocationFromJson(json);

  Map<String, dynamic> toJson() => _$CaptureManifestLocationToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum CaptureManifestLocationSource_Enum {
  @JsonValue(r'NONE')
  NONE(r'NONE');

  const CaptureManifestLocationSource_Enum(this.value);

  final String value;

  @override
  String toString() => value;
}
