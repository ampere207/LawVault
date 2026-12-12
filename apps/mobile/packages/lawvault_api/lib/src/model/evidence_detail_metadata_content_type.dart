//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'evidence_detail_metadata_content_type.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class EvidenceDetailMetadataContentType {
  /// Returns a new [EvidenceDetailMetadataContentType] instance.
  EvidenceDetailMetadataContentType({
    required this.detected,

    required this.agrees,
  });

  @JsonKey(name: r'detected', required: true, includeIfNull: true)
  final String? detected;

  @JsonKey(name: r'agrees', required: true, includeIfNull: true)
  final bool? agrees;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EvidenceDetailMetadataContentType &&
          other.detected == detected &&
          other.agrees == agrees;

  @override
  int get hashCode =>
      (detected == null ? 0 : detected.hashCode) +
      (agrees == null ? 0 : agrees.hashCode);

  factory EvidenceDetailMetadataContentType.fromJson(
    Map<String, dynamic> json,
  ) => _$EvidenceDetailMetadataContentTypeFromJson(json);

  Map<String, dynamic> toJson() =>
      _$EvidenceDetailMetadataContentTypeToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
