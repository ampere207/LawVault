//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/capture_manifest.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'create_capture_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CreateCaptureRequest {
  /// Returns a new [CreateCaptureRequest] instance.
  CreateCaptureRequest({
    required this.captureId,

    required this.deviceId,

    required this.manifest,

    required this.manifestSignature,

    required this.caseId,

    this.taskId,
  });

  @JsonKey(name: r'captureId', required: true, includeIfNull: false)
  final String captureId;

  @JsonKey(name: r'deviceId', required: true, includeIfNull: false)
  final String deviceId;

  @JsonKey(name: r'manifest', required: true, includeIfNull: false)
  final CaptureManifest manifest;

  @JsonKey(name: r'manifestSignature', required: true, includeIfNull: false)
  final String manifestSignature;

  @JsonKey(name: r'caseId', required: true, includeIfNull: false)
  final String caseId;

  @JsonKey(name: r'taskId', required: false, includeIfNull: false)
  final String? taskId;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CreateCaptureRequest &&
          other.captureId == captureId &&
          other.deviceId == deviceId &&
          other.manifest == manifest &&
          other.manifestSignature == manifestSignature &&
          other.caseId == caseId &&
          other.taskId == taskId;

  @override
  int get hashCode =>
      captureId.hashCode +
      deviceId.hashCode +
      manifest.hashCode +
      manifestSignature.hashCode +
      caseId.hashCode +
      taskId.hashCode;

  factory CreateCaptureRequest.fromJson(Map<String, dynamic> json) =>
      _$CreateCaptureRequestFromJson(json);

  Map<String, dynamic> toJson() => _$CreateCaptureRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
