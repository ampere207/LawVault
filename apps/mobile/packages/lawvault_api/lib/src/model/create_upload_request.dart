//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/sensitivity.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'create_upload_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CreateUploadRequest {
  /// Returns a new [CreateUploadRequest] instance.
  CreateUploadRequest({
    required this.filename,

    required this.mimeType,

    required this.sizeBytes,

    required this.sha256,

    this.title,

    this.description,

    this.sensitivity = Sensitivity.NORMAL,
  });

  @JsonKey(name: r'filename', required: true, includeIfNull: false)
  final String filename;

  @JsonKey(name: r'mimeType', required: true, includeIfNull: false)
  final String mimeType;

  // minimum: 0
  @JsonKey(name: r'sizeBytes', required: true, includeIfNull: false)
  final int sizeBytes;

  @JsonKey(name: r'sha256', required: true, includeIfNull: false)
  final String sha256;

  @JsonKey(name: r'title', required: false, includeIfNull: false)
  final String? title;

  @JsonKey(name: r'description', required: false, includeIfNull: false)
  final String? description;

  @JsonKey(
    defaultValue: Sensitivity.NORMAL,
    name: r'sensitivity',
    required: false,
    includeIfNull: false,
  )
  final Sensitivity? sensitivity;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CreateUploadRequest &&
          other.filename == filename &&
          other.mimeType == mimeType &&
          other.sizeBytes == sizeBytes &&
          other.sha256 == sha256 &&
          other.title == title &&
          other.description == description &&
          other.sensitivity == sensitivity;

  @override
  int get hashCode =>
      filename.hashCode +
      mimeType.hashCode +
      sizeBytes.hashCode +
      sha256.hashCode +
      title.hashCode +
      description.hashCode +
      sensitivity.hashCode;

  factory CreateUploadRequest.fromJson(Map<String, dynamic> json) =>
      _$CreateUploadRequestFromJson(json);

  Map<String, dynamic> toJson() => _$CreateUploadRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
