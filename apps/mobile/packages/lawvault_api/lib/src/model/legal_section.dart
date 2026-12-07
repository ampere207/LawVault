//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/legal_section_parts_inner.dart';
import 'package:lawvault_api/src/model/legal_hit_source.dart';
import 'package:lawvault_api/src/model/legal_section_maps_from_inner.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'legal_section.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class LegalSection {
  /// Returns a new [LegalSection] instance.
  LegalSection({
    required this.act,

    required this.section,

    required this.citation,

    required this.title,

    required this.chapter,

    required this.parts,

    required this.source_,

    required this.mapsFrom,

    required this.mapsTo,
  });

  @JsonKey(name: r'act', required: true, includeIfNull: false)
  final String act;

  @JsonKey(name: r'section', required: true, includeIfNull: false)
  final String section;

  @JsonKey(name: r'citation', required: true, includeIfNull: false)
  final String citation;

  @JsonKey(name: r'title', required: true, includeIfNull: false)
  final String title;

  @JsonKey(name: r'chapter', required: true, includeIfNull: true)
  final String? chapter;

  @JsonKey(name: r'parts', required: true, includeIfNull: false)
  final List<LegalSectionPartsInner> parts;

  @JsonKey(name: r'source', required: true, includeIfNull: false)
  final LegalHitSource source_;

  @JsonKey(name: r'mapsFrom', required: true, includeIfNull: false)
  final List<LegalSectionMapsFromInner> mapsFrom;

  @JsonKey(name: r'mapsTo', required: true, includeIfNull: false)
  final List<LegalSectionMapsFromInner> mapsTo;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LegalSection &&
          other.act == act &&
          other.section == section &&
          other.citation == citation &&
          other.title == title &&
          other.chapter == chapter &&
          other.parts == parts &&
          other.source_ == source_ &&
          other.mapsFrom == mapsFrom &&
          other.mapsTo == mapsTo;

  @override
  int get hashCode =>
      act.hashCode +
      section.hashCode +
      citation.hashCode +
      title.hashCode +
      (chapter == null ? 0 : chapter.hashCode) +
      parts.hashCode +
      source_.hashCode +
      mapsFrom.hashCode +
      mapsTo.hashCode;

  factory LegalSection.fromJson(Map<String, dynamic> json) =>
      _$LegalSectionFromJson(json);

  Map<String, dynamic> toJson() => _$LegalSectionToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
