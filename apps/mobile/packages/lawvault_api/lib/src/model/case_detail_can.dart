//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'case_detail_can.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CaseDetailCan {
  /// Returns a new [CaseDetailCan] instance.
  CaseDetailCan({
    required this.manageMembers,

    required this.upload,

    required this.edit,

    required this.viewCompliance,

    required this.generateDossier,
  });

  @JsonKey(name: r'manageMembers', required: true, includeIfNull: false)
  final bool manageMembers;

  @JsonKey(name: r'upload', required: true, includeIfNull: false)
  final bool upload;

  @JsonKey(name: r'edit', required: true, includeIfNull: false)
  final bool edit;

  @JsonKey(name: r'viewCompliance', required: true, includeIfNull: false)
  final bool viewCompliance;

  @JsonKey(name: r'generateDossier', required: true, includeIfNull: false)
  final bool generateDossier;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CaseDetailCan &&
          other.manageMembers == manageMembers &&
          other.upload == upload &&
          other.edit == edit &&
          other.viewCompliance == viewCompliance &&
          other.generateDossier == generateDossier;

  @override
  int get hashCode =>
      manageMembers.hashCode +
      upload.hashCode +
      edit.hashCode +
      viewCompliance.hashCode +
      generateDossier.hashCode;

  factory CaseDetailCan.fromJson(Map<String, dynamic> json) =>
      _$CaseDetailCanFromJson(json);

  Map<String, dynamic> toJson() => _$CaseDetailCanToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
