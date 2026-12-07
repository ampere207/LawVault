//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'legal_mapping_targets_inner.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class LegalMappingTargetsInner {
  /// Returns a new [LegalMappingTargetsInner] instance.
  LegalMappingTargetsInner({
    required this.act,

    required this.section,

    required this.citation,

    required this.note,

    required this.title,
  });

  @JsonKey(name: r'act', required: true, includeIfNull: false)
  final String act;

  @JsonKey(name: r'section', required: true, includeIfNull: false)
  final String section;

  @JsonKey(name: r'citation', required: true, includeIfNull: false)
  final String citation;

  @JsonKey(name: r'note', required: true, includeIfNull: true)
  final String? note;

  /// Null when that Act is not ingested yet.
  @JsonKey(name: r'title', required: true, includeIfNull: true)
  final String? title;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LegalMappingTargetsInner &&
          other.act == act &&
          other.section == section &&
          other.citation == citation &&
          other.note == note &&
          other.title == title;

  @override
  int get hashCode =>
      act.hashCode +
      section.hashCode +
      citation.hashCode +
      (note == null ? 0 : note.hashCode) +
      (title == null ? 0 : title.hashCode);

  factory LegalMappingTargetsInner.fromJson(Map<String, dynamic> json) =>
      _$LegalMappingTargetsInnerFromJson(json);

  Map<String, dynamic> toJson() => _$LegalMappingTargetsInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
