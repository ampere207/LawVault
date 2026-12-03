//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/upload_session.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'capture_created.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CaptureCreated {
  /// Returns a new [CaptureCreated] instance.
  CaptureCreated({
    required this.captureId,

    required this.manifestSha256,

    required this.upload,
  });

  @JsonKey(name: r'captureId', required: true, includeIfNull: false)
  final String captureId;

  @JsonKey(name: r'manifestSha256', required: true, includeIfNull: false)
  final String manifestSha256;

  @JsonKey(name: r'upload', required: true, includeIfNull: false)
  final UploadSession upload;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CaptureCreated &&
          other.captureId == captureId &&
          other.manifestSha256 == manifestSha256 &&
          other.upload == upload;

  @override
  int get hashCode =>
      captureId.hashCode + manifestSha256.hashCode + upload.hashCode;

  factory CaptureCreated.fromJson(Map<String, dynamic> json) =>
      _$CaptureCreatedFromJson(json);

  Map<String, dynamic> toJson() => _$CaptureCreatedToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
