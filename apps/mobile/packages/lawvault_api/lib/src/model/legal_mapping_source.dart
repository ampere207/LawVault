//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'legal_mapping_source.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class LegalMappingSource {
  /// Returns a new [LegalMappingSource] instance.
  LegalMappingSource({
    required this.sourceKey,

    required this.versionNote,

    required this.fileSha256,

    required this.sourceUrl,
  });

  @JsonKey(name: r'sourceKey', required: true, includeIfNull: false)
  final String sourceKey;

  @JsonKey(name: r'versionNote', required: true, includeIfNull: false)
  final String versionNote;

  @JsonKey(name: r'fileSha256', required: true, includeIfNull: false)
  final String fileSha256;

  @JsonKey(name: r'sourceUrl', required: true, includeIfNull: false)
  final String sourceUrl;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LegalMappingSource &&
          other.sourceKey == sourceKey &&
          other.versionNote == versionNote &&
          other.fileSha256 == fileSha256 &&
          other.sourceUrl == sourceUrl;

  @override
  int get hashCode =>
      sourceKey.hashCode +
      versionNote.hashCode +
      fileSha256.hashCode +
      sourceUrl.hashCode;

  factory LegalMappingSource.fromJson(Map<String, dynamic> json) =>
      _$LegalMappingSourceFromJson(json);

  Map<String, dynamic> toJson() => _$LegalMappingSourceToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
