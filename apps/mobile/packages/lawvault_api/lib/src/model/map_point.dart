//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/location_source.dart';
import 'package:lawvault_api/src/model/person_ref.dart';
import 'package:lawvault_api/src/model/integrity_state.dart';
import 'package:lawvault_api/src/model/media_type.dart';
import 'package:lawvault_api/src/model/time_source.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'map_point.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MapPoint {
  /// Returns a new [MapPoint] instance.
  MapPoint({
    required this.evidenceId,

    required this.code,

    required this.title,

    required this.mediaType,

    required this.integrity,

    required this.lat,

    required this.lon,

    required this.accuracyM,

    required this.locationSource,

    required this.capturedAt,

    required this.capturedAtSource,

    required this.receivedAt,

    required this.collector,

    required this.deviceId,

    required this.taskId,
  });

  @JsonKey(name: r'evidenceId', required: true, includeIfNull: false)
  final String evidenceId;

  @JsonKey(name: r'code', required: true, includeIfNull: false)
  final String code;

  @JsonKey(name: r'title', required: true, includeIfNull: false)
  final String title;

  @JsonKey(name: r'mediaType', required: true, includeIfNull: false)
  final MediaType mediaType;

  @JsonKey(name: r'integrity', required: true, includeIfNull: false)
  final IntegrityState integrity;

  @JsonKey(name: r'lat', required: true, includeIfNull: false)
  final num lat;

  @JsonKey(name: r'lon', required: true, includeIfNull: false)
  final num lon;

  /// Claimed accuracy radius; null = unknown.
  @JsonKey(name: r'accuracyM', required: true, includeIfNull: true)
  final num? accuracyM;

  @JsonKey(name: r'locationSource', required: true, includeIfNull: false)
  final LocationSource locationSource;

  @JsonKey(name: r'capturedAt', required: true, includeIfNull: true)
  final DateTime? capturedAt;

  @JsonKey(name: r'capturedAtSource', required: true, includeIfNull: true)
  final TimeSource? capturedAtSource;

  @JsonKey(name: r'receivedAt', required: true, includeIfNull: false)
  final DateTime receivedAt;

  @JsonKey(name: r'collector', required: true, includeIfNull: true)
  final PersonRef? collector;

  @JsonKey(name: r'deviceId', required: true, includeIfNull: true)
  final String? deviceId;

  @JsonKey(name: r'taskId', required: true, includeIfNull: true)
  final String? taskId;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MapPoint &&
          other.evidenceId == evidenceId &&
          other.code == code &&
          other.title == title &&
          other.mediaType == mediaType &&
          other.integrity == integrity &&
          other.lat == lat &&
          other.lon == lon &&
          other.accuracyM == accuracyM &&
          other.locationSource == locationSource &&
          other.capturedAt == capturedAt &&
          other.capturedAtSource == capturedAtSource &&
          other.receivedAt == receivedAt &&
          other.collector == collector &&
          other.deviceId == deviceId &&
          other.taskId == taskId;

  @override
  int get hashCode =>
      evidenceId.hashCode +
      code.hashCode +
      title.hashCode +
      mediaType.hashCode +
      integrity.hashCode +
      lat.hashCode +
      lon.hashCode +
      (accuracyM == null ? 0 : accuracyM.hashCode) +
      locationSource.hashCode +
      (capturedAt == null ? 0 : capturedAt.hashCode) +
      (capturedAtSource == null ? 0 : capturedAtSource.hashCode) +
      receivedAt.hashCode +
      (collector == null ? 0 : collector.hashCode) +
      (deviceId == null ? 0 : deviceId.hashCode) +
      (taskId == null ? 0 : taskId.hashCode);

  factory MapPoint.fromJson(Map<String, dynamic> json) =>
      _$MapPointFromJson(json);

  Map<String, dynamic> toJson() => _$MapPointToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
