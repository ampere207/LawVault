//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'legal_ref.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class LegalRef {
  /// Returns a new [LegalRef] instance.
  LegalRef({
    required this.citation,

    required this.act,

    required this.section,

    required this.subsection,

    required this.title,

    required this.inCorpus,

    required this.sourceKey,

    required this.versionNote,
  });

  /// e.g. \"BNSS §105\".
  @JsonKey(name: r'citation', required: true, includeIfNull: false)
  final String citation;

  @JsonKey(name: r'act', required: true, includeIfNull: false)
  final String act;

  @JsonKey(name: r'section', required: true, includeIfNull: false)
  final String section;

  @JsonKey(name: r'subsection', required: true, includeIfNull: true)
  final String? subsection;

  /// Stored title; null when that section is not in the corpus.
  @JsonKey(name: r'title', required: true, includeIfNull: true)
  final String? title;

  @JsonKey(name: r'inCorpus', required: true, includeIfNull: false)
  final bool inCorpus;

  @JsonKey(name: r'sourceKey', required: true, includeIfNull: true)
  final String? sourceKey;

  @JsonKey(name: r'versionNote', required: true, includeIfNull: true)
  final String? versionNote;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LegalRef &&
          other.citation == citation &&
          other.act == act &&
          other.section == section &&
          other.subsection == subsection &&
          other.title == title &&
          other.inCorpus == inCorpus &&
          other.sourceKey == sourceKey &&
          other.versionNote == versionNote;

  @override
  int get hashCode =>
      citation.hashCode +
      act.hashCode +
      section.hashCode +
      (subsection == null ? 0 : subsection.hashCode) +
      (title == null ? 0 : title.hashCode) +
      inCorpus.hashCode +
      (sourceKey == null ? 0 : sourceKey.hashCode) +
      (versionNote == null ? 0 : versionNote.hashCode);

  factory LegalRef.fromJson(Map<String, dynamic> json) =>
      _$LegalRefFromJson(json);

  Map<String, dynamic> toJson() => _$LegalRefToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
