//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'legal_section_parts_inner.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class LegalSectionPartsInner {
  /// Returns a new [LegalSectionPartsInner] instance.
  LegalSectionPartsInner({required this.subsection, required this.text});

  @JsonKey(name: r'subsection', required: true, includeIfNull: true)
  final String? subsection;

  @JsonKey(name: r'text', required: true, includeIfNull: false)
  final String text;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LegalSectionPartsInner &&
          other.subsection == subsection &&
          other.text == text;

  @override
  int get hashCode =>
      (subsection == null ? 0 : subsection.hashCode) + text.hashCode;

  factory LegalSectionPartsInner.fromJson(Map<String, dynamic> json) =>
      _$LegalSectionPartsInnerFromJson(json);

  Map<String, dynamic> toJson() => _$LegalSectionPartsInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
