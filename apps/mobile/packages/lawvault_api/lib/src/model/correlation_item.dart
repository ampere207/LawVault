//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'correlation_item.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CorrelationItem {
  /// Returns a new [CorrelationItem] instance.
  CorrelationItem({
    required this.id,

    required this.code,

    required this.title,

    required this.mediaType,

    required this.capturedAt,

    required this.lat,

    required this.lon,

    required this.deviceId,

    required this.collector,

    required this.sha256,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'code', required: true, includeIfNull: false)
  final String code;

  @JsonKey(name: r'title', required: true, includeIfNull: false)
  final String title;

  @JsonKey(name: r'mediaType', required: true, includeIfNull: false)
  final String mediaType;

  @JsonKey(name: r'capturedAt', required: true, includeIfNull: true)
  final DateTime? capturedAt;

  @JsonKey(name: r'lat', required: true, includeIfNull: true)
  final num? lat;

  @JsonKey(name: r'lon', required: true, includeIfNull: true)
  final num? lon;

  @JsonKey(name: r'deviceId', required: true, includeIfNull: true)
  final String? deviceId;

  @JsonKey(name: r'collector', required: true, includeIfNull: true)
  final String? collector;

  @JsonKey(name: r'sha256', required: true, includeIfNull: false)
  final String sha256;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CorrelationItem &&
          other.id == id &&
          other.code == code &&
          other.title == title &&
          other.mediaType == mediaType &&
          other.capturedAt == capturedAt &&
          other.lat == lat &&
          other.lon == lon &&
          other.deviceId == deviceId &&
          other.collector == collector &&
          other.sha256 == sha256;

  @override
  int get hashCode =>
      id.hashCode +
      code.hashCode +
      title.hashCode +
      mediaType.hashCode +
      (capturedAt == null ? 0 : capturedAt.hashCode) +
      (lat == null ? 0 : lat.hashCode) +
      (lon == null ? 0 : lon.hashCode) +
      (deviceId == null ? 0 : deviceId.hashCode) +
      (collector == null ? 0 : collector.hashCode) +
      sha256.hashCode;

  factory CorrelationItem.fromJson(Map<String, dynamic> json) =>
      _$CorrelationItemFromJson(json);

  Map<String, dynamic> toJson() => _$CorrelationItemToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
