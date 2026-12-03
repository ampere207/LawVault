//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/capture_manifest_location.dart';
import 'package:lawvault_api/src/model/capture_manifest_file.dart';
import 'package:lawvault_api/src/model/capture_manifest_captured_at.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'capture_manifest.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CaptureManifest {
  /// Returns a new [CaptureManifest] instance.
  CaptureManifest({
    required this.v,

    required this.captureId,

    required this.deviceId,

    required this.userId,

    required this.caseId,

    required this.taskId,

    required this.file,

    required this.capturedAt,

    required this.deviceClockOffsetSec,

    required this.location,

    required this.captureMode,

    required this.notes,

    required this.missingFields,

    required this.appVersion,
  });

  /// Manifest format version (1).
  // minimum: 1
  // maximum: 1
  @JsonKey(name: r'v', required: true, includeIfNull: false)
  final int v;

  @JsonKey(name: r'captureId', required: true, includeIfNull: false)
  final String captureId;

  @JsonKey(name: r'deviceId', required: true, includeIfNull: false)
  final String deviceId;

  @JsonKey(name: r'userId', required: true, includeIfNull: false)
  final String userId;

  @JsonKey(name: r'caseId', required: true, includeIfNull: false)
  final String caseId;

  @JsonKey(name: r'taskId', required: true, includeIfNull: true)
  final String? taskId;

  @JsonKey(name: r'file', required: true, includeIfNull: false)
  final CaptureManifestFile file;

  @JsonKey(name: r'capturedAt', required: true, includeIfNull: false)
  final CaptureManifestCapturedAt capturedAt;

  @JsonKey(name: r'deviceClockOffsetSec', required: true, includeIfNull: true)
  final int? deviceClockOffsetSec;

  @JsonKey(name: r'location', required: true, includeIfNull: false)
  final CaptureManifestLocation location;

  @JsonKey(name: r'captureMode', required: true, includeIfNull: false)
  final CaptureManifestCaptureModeEnum captureMode;

  @JsonKey(name: r'notes', required: true, includeIfNull: true)
  final String? notes;

  @JsonKey(name: r'missingFields', required: true, includeIfNull: false)
  final List<String> missingFields;

  @JsonKey(name: r'appVersion', required: true, includeIfNull: false)
  final String appVersion;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CaptureManifest &&
          other.v == v &&
          other.captureId == captureId &&
          other.deviceId == deviceId &&
          other.userId == userId &&
          other.caseId == caseId &&
          other.taskId == taskId &&
          other.file == file &&
          other.capturedAt == capturedAt &&
          other.deviceClockOffsetSec == deviceClockOffsetSec &&
          other.location == location &&
          other.captureMode == captureMode &&
          other.notes == notes &&
          other.missingFields == missingFields &&
          other.appVersion == appVersion;

  @override
  int get hashCode =>
      v.hashCode +
      captureId.hashCode +
      deviceId.hashCode +
      userId.hashCode +
      caseId.hashCode +
      (taskId == null ? 0 : taskId.hashCode) +
      file.hashCode +
      capturedAt.hashCode +
      (deviceClockOffsetSec == null ? 0 : deviceClockOffsetSec.hashCode) +
      location.hashCode +
      captureMode.hashCode +
      (notes == null ? 0 : notes.hashCode) +
      missingFields.hashCode +
      appVersion.hashCode;

  factory CaptureManifest.fromJson(Map<String, dynamic> json) =>
      _$CaptureManifestFromJson(json);

  Map<String, dynamic> toJson() => _$CaptureManifestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum CaptureManifestCaptureModeEnum {
  @JsonValue(r'PHOTO')
  PHOTO(r'PHOTO'),
  @JsonValue(r'VIDEO')
  VIDEO(r'VIDEO'),
  @JsonValue(r'AUDIO')
  AUDIO(r'AUDIO'),
  @JsonValue(r'FILE')
  FILE(r'FILE');

  const CaptureManifestCaptureModeEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
