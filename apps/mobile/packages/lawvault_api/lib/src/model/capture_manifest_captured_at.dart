//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'capture_manifest_captured_at.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CaptureManifestCapturedAt {
  /// Returns a new [CaptureManifestCapturedAt] instance.
  CaptureManifestCapturedAt({required this.value, required this.source_});

  @JsonKey(name: r'value', required: true, includeIfNull: false)
  final DateTime value;

  @JsonKey(name: r'source', required: true, includeIfNull: false)
  final CaptureManifestCapturedAtSource_Enum source_;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CaptureManifestCapturedAt &&
          other.value == value &&
          other.source_ == source_;

  @override
  int get hashCode => value.hashCode + source_.hashCode;

  factory CaptureManifestCapturedAt.fromJson(Map<String, dynamic> json) =>
      _$CaptureManifestCapturedAtFromJson(json);

  Map<String, dynamic> toJson() => _$CaptureManifestCapturedAtToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum CaptureManifestCapturedAtSource_Enum {
  @JsonValue(r'DEVICE')
  DEVICE(r'DEVICE');

  const CaptureManifestCapturedAtSource_Enum(this.value);

  final String value;

  @override
  String toString() => value;
}
