//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/upload_session.dart';
import 'package:lawvault_api/src/model/capture_status_tsa.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'capture_status.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CaptureStatus {
  /// Returns a new [CaptureStatus] instance.
  CaptureStatus({
    required this.captureId,

    required this.upload,

    required this.evidenceId,

    required this.evidenceCode,

    required this.onLedger,

    required this.tsa,
  });

  @JsonKey(name: r'captureId', required: true, includeIfNull: false)
  final String captureId;

  @JsonKey(name: r'upload', required: true, includeIfNull: false)
  final UploadSession upload;

  @JsonKey(name: r'evidenceId', required: true, includeIfNull: true)
  final String? evidenceId;

  @JsonKey(name: r'evidenceCode', required: true, includeIfNull: true)
  final String? evidenceCode;

  @JsonKey(name: r'onLedger', required: true, includeIfNull: false)
  final bool onLedger;

  @JsonKey(name: r'tsa', required: true, includeIfNull: true)
  final CaptureStatusTsa? tsa;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CaptureStatus &&
          other.captureId == captureId &&
          other.upload == upload &&
          other.evidenceId == evidenceId &&
          other.evidenceCode == evidenceCode &&
          other.onLedger == onLedger &&
          other.tsa == tsa;

  @override
  int get hashCode =>
      captureId.hashCode +
      upload.hashCode +
      (evidenceId == null ? 0 : evidenceId.hashCode) +
      (evidenceCode == null ? 0 : evidenceCode.hashCode) +
      onLedger.hashCode +
      (tsa == null ? 0 : tsa.hashCode);

  factory CaptureStatus.fromJson(Map<String, dynamic> json) =>
      _$CaptureStatusFromJson(json);

  Map<String, dynamic> toJson() => _$CaptureStatusToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
