//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'capture_manifest_location_any_of1.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CaptureManifestLocationAnyOf1 {
  /// Returns a new [CaptureManifestLocationAnyOf1] instance.
  CaptureManifestLocationAnyOf1({required this.source_});

  @JsonKey(name: r'source', required: true, includeIfNull: false)
  final CaptureManifestLocationAnyOf1Source_Enum source_;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CaptureManifestLocationAnyOf1 && other.source_ == source_;

  @override
  int get hashCode => source_.hashCode;

  factory CaptureManifestLocationAnyOf1.fromJson(Map<String, dynamic> json) =>
      _$CaptureManifestLocationAnyOf1FromJson(json);

  Map<String, dynamic> toJson() => _$CaptureManifestLocationAnyOf1ToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum CaptureManifestLocationAnyOf1Source_Enum {
  @JsonValue(r'NONE')
  NONE(r'NONE');

  const CaptureManifestLocationAnyOf1Source_Enum(this.value);

  final String value;

  @override
  String toString() => value;
}
