//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'legal_mapping_from.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class LegalMappingFrom {
  /// Returns a new [LegalMappingFrom] instance.
  LegalMappingFrom({required this.act, required this.section});

  @JsonKey(name: r'act', required: true, includeIfNull: false)
  final String act;

  @JsonKey(name: r'section', required: true, includeIfNull: false)
  final String section;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LegalMappingFrom && other.act == act && other.section == section;

  @override
  int get hashCode => act.hashCode + section.hashCode;

  factory LegalMappingFrom.fromJson(Map<String, dynamic> json) =>
      _$LegalMappingFromFromJson(json);

  Map<String, dynamic> toJson() => _$LegalMappingFromToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
