//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/legal_hit_source.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'legal_hit.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class LegalHit {
  /// Returns a new [LegalHit] instance.
  LegalHit({
    required this.act,

    required this.section,

    required this.subsection,

    required this.citation,

    required this.title,

    required this.chapter,

    required this.excerpt,

    required this.matchedTerms,

    required this.score,

    required this.source_,
  });

  @JsonKey(name: r'act', required: true, includeIfNull: false)
  final String act;

  @JsonKey(name: r'section', required: true, includeIfNull: false)
  final String section;

  @JsonKey(name: r'subsection', required: true, includeIfNull: true)
  final String? subsection;

  /// Exact citation, e.g. \"BNS §303(2)\".
  @JsonKey(name: r'citation', required: true, includeIfNull: false)
  final String citation;

  @JsonKey(name: r'title', required: true, includeIfNull: false)
  final String title;

  @JsonKey(name: r'chapter', required: true, includeIfNull: true)
  final String? chapter;

  /// Quoted from the stored text; matched words are wrapped in ⟦ ⟧ (render as plain text).
  @JsonKey(name: r'excerpt', required: true, includeIfNull: false)
  final String excerpt;

  @JsonKey(name: r'matchedTerms', required: true, includeIfNull: false)
  final List<String> matchedTerms;

  /// Rank-fusion score; only meaningful within one result list.
  @JsonKey(name: r'score', required: true, includeIfNull: false)
  final num score;

  @JsonKey(name: r'source', required: true, includeIfNull: false)
  final LegalHitSource source_;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LegalHit &&
          other.act == act &&
          other.section == section &&
          other.subsection == subsection &&
          other.citation == citation &&
          other.title == title &&
          other.chapter == chapter &&
          other.excerpt == excerpt &&
          other.matchedTerms == matchedTerms &&
          other.score == score &&
          other.source_ == source_;

  @override
  int get hashCode =>
      act.hashCode +
      section.hashCode +
      (subsection == null ? 0 : subsection.hashCode) +
      citation.hashCode +
      title.hashCode +
      (chapter == null ? 0 : chapter.hashCode) +
      excerpt.hashCode +
      matchedTerms.hashCode +
      score.hashCode +
      source_.hashCode;

  factory LegalHit.fromJson(Map<String, dynamic> json) =>
      _$LegalHitFromJson(json);

  Map<String, dynamic> toJson() => _$LegalHitToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
