//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'legal_section_maps_from_inner.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class LegalSectionMapsFromInner {
  /// Returns a new [LegalSectionMapsFromInner] instance.
  LegalSectionMapsFromInner({
    required this.act,

    required this.section,

    required this.note,
  });

  @JsonKey(name: r'act', required: true, includeIfNull: false)
  final String act;

  @JsonKey(name: r'section', required: true, includeIfNull: false)
  final String section;

  @JsonKey(name: r'note', required: true, includeIfNull: true)
  final String? note;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LegalSectionMapsFromInner &&
          other.act == act &&
          other.section == section &&
          other.note == note;

  @override
  int get hashCode =>
      act.hashCode + section.hashCode + (note == null ? 0 : note.hashCode);

  factory LegalSectionMapsFromInner.fromJson(Map<String, dynamic> json) =>
      _$LegalSectionMapsFromInnerFromJson(json);

  Map<String, dynamic> toJson() => _$LegalSectionMapsFromInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
