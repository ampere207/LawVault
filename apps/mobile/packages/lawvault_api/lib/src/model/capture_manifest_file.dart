//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'capture_manifest_file.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CaptureManifestFile {
  /// Returns a new [CaptureManifestFile] instance.
  CaptureManifestFile({
    required this.sha256,

    required this.sizeBytes,

    required this.mimeType,

    required this.originalName,
  });

  @JsonKey(name: r'sha256', required: true, includeIfNull: false)
  final String sha256;

  // minimum: 0
  @JsonKey(name: r'sizeBytes', required: true, includeIfNull: false)
  final int sizeBytes;

  @JsonKey(name: r'mimeType', required: true, includeIfNull: false)
  final String mimeType;

  @JsonKey(name: r'originalName', required: true, includeIfNull: false)
  final String originalName;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CaptureManifestFile &&
          other.sha256 == sha256 &&
          other.sizeBytes == sizeBytes &&
          other.mimeType == mimeType &&
          other.originalName == originalName;

  @override
  int get hashCode =>
      sha256.hashCode +
      sizeBytes.hashCode +
      mimeType.hashCode +
      originalName.hashCode;

  factory CaptureManifestFile.fromJson(Map<String, dynamic> json) =>
      _$CaptureManifestFileFromJson(json);

  Map<String, dynamic> toJson() => _$CaptureManifestFileToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
