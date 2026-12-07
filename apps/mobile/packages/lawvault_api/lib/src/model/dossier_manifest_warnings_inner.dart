//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'dossier_manifest_warnings_inner.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class DossierManifestWarningsInner {
  /// Returns a new [DossierManifestWarningsInner] instance.
  DossierManifestWarningsInner({
    required this.rule,

    required this.severity,

    required this.evidenceIds,
  });

  @JsonKey(name: r'rule', required: true, includeIfNull: false)
  final String rule;

  @JsonKey(name: r'severity', required: true, includeIfNull: false)
  final DossierManifestWarningsInnerSeverityEnum severity;

  @JsonKey(name: r'evidenceIds', required: true, includeIfNull: false)
  final List<String> evidenceIds;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DossierManifestWarningsInner &&
          other.rule == rule &&
          other.severity == severity &&
          other.evidenceIds == evidenceIds;

  @override
  int get hashCode => rule.hashCode + severity.hashCode + evidenceIds.hashCode;

  factory DossierManifestWarningsInner.fromJson(Map<String, dynamic> json) =>
      _$DossierManifestWarningsInnerFromJson(json);

  Map<String, dynamic> toJson() => _$DossierManifestWarningsInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum DossierManifestWarningsInnerSeverityEnum {
  @JsonValue(r'INFO')
  INFO(r'INFO'),
  @JsonValue(r'WARN')
  WARN(r'WARN'),
  @JsonValue(r'BLOCKER')
  BLOCKER(r'BLOCKER');

  const DossierManifestWarningsInnerSeverityEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
