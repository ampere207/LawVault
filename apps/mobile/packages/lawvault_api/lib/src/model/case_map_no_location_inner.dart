//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/media_type.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'case_map_no_location_inner.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CaseMapNoLocationInner {
  /// Returns a new [CaseMapNoLocationInner] instance.
  CaseMapNoLocationInner({
    required this.evidenceId,

    required this.code,

    required this.title,

    required this.mediaType,

    required this.receivedAt,
  });

  @JsonKey(name: r'evidenceId', required: true, includeIfNull: false)
  final String evidenceId;

  @JsonKey(name: r'code', required: true, includeIfNull: false)
  final String code;

  @JsonKey(name: r'title', required: true, includeIfNull: false)
  final String title;

  @JsonKey(name: r'mediaType', required: true, includeIfNull: false)
  final MediaType mediaType;

  @JsonKey(name: r'receivedAt', required: true, includeIfNull: false)
  final DateTime receivedAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CaseMapNoLocationInner &&
          other.evidenceId == evidenceId &&
          other.code == code &&
          other.title == title &&
          other.mediaType == mediaType &&
          other.receivedAt == receivedAt;

  @override
  int get hashCode =>
      evidenceId.hashCode +
      code.hashCode +
      title.hashCode +
      mediaType.hashCode +
      receivedAt.hashCode;

  factory CaseMapNoLocationInner.fromJson(Map<String, dynamic> json) =>
      _$CaseMapNoLocationInnerFromJson(json);

  Map<String, dynamic> toJson() => _$CaseMapNoLocationInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
