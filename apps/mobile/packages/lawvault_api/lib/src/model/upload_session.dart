//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/upload_state.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'upload_session.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class UploadSession {
  /// Returns a new [UploadSession] instance.
  UploadSession({
    required this.id,

    required this.caseId,

    required this.uploadUrl,

    required this.state,

    required this.offset,

    required this.sizeBytes,

    required this.evidenceId,

    required this.failureCode,

    required this.expiresAt,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'caseId', required: true, includeIfNull: false)
  final String caseId;

  @JsonKey(name: r'uploadUrl', required: true, includeIfNull: false)
  final String uploadUrl;

  @JsonKey(name: r'state', required: true, includeIfNull: false)
  final UploadState state;

  @JsonKey(name: r'offset', required: true, includeIfNull: false)
  final int offset;

  @JsonKey(name: r'sizeBytes', required: true, includeIfNull: false)
  final int sizeBytes;

  @JsonKey(name: r'evidenceId', required: true, includeIfNull: true)
  final String? evidenceId;

  @JsonKey(name: r'failureCode', required: true, includeIfNull: true)
  final String? failureCode;

  @JsonKey(name: r'expiresAt', required: true, includeIfNull: false)
  final DateTime expiresAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UploadSession &&
          other.id == id &&
          other.caseId == caseId &&
          other.uploadUrl == uploadUrl &&
          other.state == state &&
          other.offset == offset &&
          other.sizeBytes == sizeBytes &&
          other.evidenceId == evidenceId &&
          other.failureCode == failureCode &&
          other.expiresAt == expiresAt;

  @override
  int get hashCode =>
      id.hashCode +
      caseId.hashCode +
      uploadUrl.hashCode +
      state.hashCode +
      offset.hashCode +
      sizeBytes.hashCode +
      (evidenceId == null ? 0 : evidenceId.hashCode) +
      (failureCode == null ? 0 : failureCode.hashCode) +
      expiresAt.hashCode;

  factory UploadSession.fromJson(Map<String, dynamic> json) =>
      _$UploadSessionFromJson(json);

  Map<String, dynamic> toJson() => _$UploadSessionToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
