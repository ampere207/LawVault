//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'copilot_citation.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CopilotCitation {
  /// Returns a new [CopilotCitation] instance.
  CopilotCitation({
    required this.ref,

    required this.kind,

    required this.targetId,

    required this.label,
  });

  /// What the answer cites, e.g. LV-EV-2026-000012, LV-TSK-1a2b3c4d, BNS §103.
  @JsonKey(name: r'ref', required: true, includeIfNull: false)
  final String ref;

  @JsonKey(name: r'kind', required: true, includeIfNull: false)
  final CopilotCitationKindEnum kind;

  /// Id to open: evidence/task/correlation UUID; null for legal.
  @JsonKey(name: r'targetId', required: true, includeIfNull: true)
  final String? targetId;

  @JsonKey(name: r'label', required: true, includeIfNull: false)
  final String label;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CopilotCitation &&
          other.ref == ref &&
          other.kind == kind &&
          other.targetId == targetId &&
          other.label == label;

  @override
  int get hashCode =>
      ref.hashCode +
      kind.hashCode +
      (targetId == null ? 0 : targetId.hashCode) +
      label.hashCode;

  factory CopilotCitation.fromJson(Map<String, dynamic> json) =>
      _$CopilotCitationFromJson(json);

  Map<String, dynamic> toJson() => _$CopilotCitationToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum CopilotCitationKindEnum {
  @JsonValue(r'CASE')
  CASE(r'CASE'),
  @JsonValue(r'EVIDENCE')
  EVIDENCE(r'EVIDENCE'),
  @JsonValue(r'TASK')
  TASK(r'TASK'),
  @JsonValue(r'CORRELATION')
  CORRELATION(r'CORRELATION'),
  @JsonValue(r'LEGAL')
  LEGAL(r'LEGAL');

  const CopilotCitationKindEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
