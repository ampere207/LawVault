//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'capture_manifest_location_any_of.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CaptureManifestLocationAnyOf {
  /// Returns a new [CaptureManifestLocationAnyOf] instance.
  CaptureManifestLocationAnyOf({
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
  final CaptureManifestLocationAnyOfSource_Enum source_;

  // minimum: 0
  @JsonKey(name: r'fixAgeSec', required: true, includeIfNull: false)
  final int fixAgeSec;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CaptureManifestLocationAnyOf &&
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

  factory CaptureManifestLocationAnyOf.fromJson(Map<String, dynamic> json) =>
      _$CaptureManifestLocationAnyOfFromJson(json);

  Map<String, dynamic> toJson() => _$CaptureManifestLocationAnyOfToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum CaptureManifestLocationAnyOfSource_Enum {
  @JsonValue(r'GPS')
  GPS(r'GPS'),
  @JsonValue(r'NETWORK')
  NETWORK(r'NETWORK');

  const CaptureManifestLocationAnyOfSource_Enum(this.value);

  final String value;

  @override
  String toString() => value;
}
