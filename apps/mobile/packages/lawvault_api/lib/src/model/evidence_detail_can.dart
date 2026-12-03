//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'evidence_detail_can.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class EvidenceDetailCan {
  /// Returns a new [EvidenceDetailCan] instance.
  EvidenceDetailCan({required this.viewContent, required this.verify});

  @JsonKey(name: r'viewContent', required: true, includeIfNull: false)
  final bool viewContent;

  @JsonKey(name: r'verify', required: true, includeIfNull: false)
  final bool verify;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EvidenceDetailCan &&
          other.viewContent == viewContent &&
          other.verify == verify;

  @override
  int get hashCode => viewContent.hashCode + verify.hashCode;

  factory EvidenceDetailCan.fromJson(Map<String, dynamic> json) =>
      _$EvidenceDetailCanFromJson(json);

  Map<String, dynamic> toJson() => _$EvidenceDetailCanToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
