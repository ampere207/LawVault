//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'approval_evidence.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ApprovalEvidence {
  /// Returns a new [ApprovalEvidence] instance.
  ApprovalEvidence({required this.id, required this.code, required this.title});

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'code', required: true, includeIfNull: false)
  final String code;

  @JsonKey(name: r'title', required: true, includeIfNull: false)
  final String title;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ApprovalEvidence &&
          other.id == id &&
          other.code == code &&
          other.title == title;

  @override
  int get hashCode => id.hashCode + code.hashCode + title.hashCode;

  factory ApprovalEvidence.fromJson(Map<String, dynamic> json) =>
      _$ApprovalEvidenceFromJson(json);

  Map<String, dynamic> toJson() => _$ApprovalEvidenceToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
