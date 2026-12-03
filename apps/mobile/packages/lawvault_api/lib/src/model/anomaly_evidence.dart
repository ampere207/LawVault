//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'anomaly_evidence.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AnomalyEvidence {
  /// Returns a new [AnomalyEvidence] instance.
  AnomalyEvidence({
    required this.id,

    required this.code,

    required this.title,

    required this.mediaType,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'code', required: true, includeIfNull: false)
  final String code;

  @JsonKey(name: r'title', required: true, includeIfNull: false)
  final String title;

  @JsonKey(name: r'mediaType', required: true, includeIfNull: false)
  final String mediaType;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AnomalyEvidence &&
          other.id == id &&
          other.code == code &&
          other.title == title &&
          other.mediaType == mediaType;

  @override
  int get hashCode =>
      id.hashCode + code.hashCode + title.hashCode + mediaType.hashCode;

  factory AnomalyEvidence.fromJson(Map<String, dynamic> json) =>
      _$AnomalyEvidenceFromJson(json);

  Map<String, dynamic> toJson() => _$AnomalyEvidenceToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
