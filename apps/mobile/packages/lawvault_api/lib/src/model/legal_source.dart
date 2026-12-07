//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'legal_source.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class LegalSource {
  /// Returns a new [LegalSource] instance.
  LegalSource({
    required this.key,

    required this.act,

    required this.title,

    required this.sourceUrl,

    required this.fileSha256,

    required this.versionNote,

    required this.retrievedAt,

    required this.ingestedAt,

    required this.sectionCount,
  });

  @JsonKey(name: r'key', required: true, includeIfNull: false)
  final String key;

  @JsonKey(name: r'act', required: true, includeIfNull: false)
  final String act;

  @JsonKey(name: r'title', required: true, includeIfNull: false)
  final String title;

  @JsonKey(name: r'sourceUrl', required: true, includeIfNull: false)
  final String sourceUrl;

  @JsonKey(name: r'fileSha256', required: true, includeIfNull: false)
  final String fileSha256;

  @JsonKey(name: r'versionNote', required: true, includeIfNull: false)
  final String versionNote;

  @JsonKey(name: r'retrievedAt', required: true, includeIfNull: false)
  final DateTime retrievedAt;

  @JsonKey(name: r'ingestedAt', required: true, includeIfNull: false)
  final DateTime ingestedAt;

  @JsonKey(name: r'sectionCount', required: true, includeIfNull: false)
  final int sectionCount;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LegalSource &&
          other.key == key &&
          other.act == act &&
          other.title == title &&
          other.sourceUrl == sourceUrl &&
          other.fileSha256 == fileSha256 &&
          other.versionNote == versionNote &&
          other.retrievedAt == retrievedAt &&
          other.ingestedAt == ingestedAt &&
          other.sectionCount == sectionCount;

  @override
  int get hashCode =>
      key.hashCode +
      act.hashCode +
      title.hashCode +
      sourceUrl.hashCode +
      fileSha256.hashCode +
      versionNote.hashCode +
      retrievedAt.hashCode +
      ingestedAt.hashCode +
      sectionCount.hashCode;

  factory LegalSource.fromJson(Map<String, dynamic> json) =>
      _$LegalSourceFromJson(json);

  Map<String, dynamic> toJson() => _$LegalSourceToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
