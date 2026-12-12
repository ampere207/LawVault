//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/evidence_detail_metadata_content_type.dart';
import 'package:lawvault_api/src/model/evidence_detail_metadata_location.dart';
import 'package:lawvault_api/src/model/time_claim.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'evidence_detail_metadata.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class EvidenceDetailMetadata {
  /// Returns a new [EvidenceDetailMetadata] instance.
  EvidenceDetailMetadata({
    required this.capturedAt,

    required this.receivedAt,

    required this.location,

    required this.missingFields,

    required this.userNotes,

    required this.contentType,
  });

  @JsonKey(name: r'capturedAt', required: true, includeIfNull: true)
  final TimeClaim? capturedAt;

  @JsonKey(name: r'receivedAt', required: true, includeIfNull: false)
  final TimeClaim receivedAt;

  @JsonKey(name: r'location', required: true, includeIfNull: true)
  final EvidenceDetailMetadataLocation? location;

  @JsonKey(name: r'missingFields', required: true, includeIfNull: false)
  final List<String> missingFields;

  @JsonKey(name: r'userNotes', required: true, includeIfNull: true)
  final String? userNotes;

  @JsonKey(name: r'contentType', required: true, includeIfNull: false)
  final EvidenceDetailMetadataContentType contentType;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EvidenceDetailMetadata &&
          other.capturedAt == capturedAt &&
          other.receivedAt == receivedAt &&
          other.location == location &&
          other.missingFields == missingFields &&
          other.userNotes == userNotes &&
          other.contentType == contentType;

  @override
  int get hashCode =>
      (capturedAt == null ? 0 : capturedAt.hashCode) +
      receivedAt.hashCode +
      (location == null ? 0 : location.hashCode) +
      missingFields.hashCode +
      (userNotes == null ? 0 : userNotes.hashCode) +
      contentType.hashCode;

  factory EvidenceDetailMetadata.fromJson(Map<String, dynamic> json) =>
      _$EvidenceDetailMetadataFromJson(json);

  Map<String, dynamic> toJson() => _$EvidenceDetailMetadataToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
