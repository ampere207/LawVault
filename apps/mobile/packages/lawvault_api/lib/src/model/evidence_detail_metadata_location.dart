//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'evidence_detail_metadata_location.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class EvidenceDetailMetadataLocation {
  /// Returns a new [EvidenceDetailMetadataLocation] instance.
  EvidenceDetailMetadataLocation({
    required this.lat,

    required this.lon,

    required this.accuracyM,

    required this.source_,
  });

  @JsonKey(name: r'lat', required: true, includeIfNull: false)
  final num lat;

  @JsonKey(name: r'lon', required: true, includeIfNull: false)
  final num lon;

  @JsonKey(name: r'accuracyM', required: true, includeIfNull: true)
  final num? accuracyM;

  @JsonKey(name: r'source', required: true, includeIfNull: false)
  final EvidenceDetailMetadataLocationSource_Enum source_;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EvidenceDetailMetadataLocation &&
          other.lat == lat &&
          other.lon == lon &&
          other.accuracyM == accuracyM &&
          other.source_ == source_;

  @override
  int get hashCode =>
      lat.hashCode +
      lon.hashCode +
      (accuracyM == null ? 0 : accuracyM.hashCode) +
      source_.hashCode;

  factory EvidenceDetailMetadataLocation.fromJson(Map<String, dynamic> json) =>
      _$EvidenceDetailMetadataLocationFromJson(json);

  Map<String, dynamic> toJson() => _$EvidenceDetailMetadataLocationToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum EvidenceDetailMetadataLocationSource_Enum {
  @JsonValue(r'GPS')
  GPS(r'GPS'),
  @JsonValue(r'NETWORK')
  NETWORK(r'NETWORK'),
  @JsonValue(r'MANUAL')
  MANUAL(r'MANUAL'),
  @JsonValue(r'EXIF')
  EXIF(r'EXIF'),
  @JsonValue(r'NONE')
  NONE(r'NONE');

  const EvidenceDetailMetadataLocationSource_Enum(this.value);

  final String value;

  @override
  String toString() => value;
}
