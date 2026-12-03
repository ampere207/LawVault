//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/extracted_kind.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'extracted_content.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ExtractedContent {
  /// Returns a new [ExtractedContent] instance.
  ExtractedContent({
    required this.id,

    required this.kind,

    required this.runId,

    required this.derivativeId,

    required this.derivativeCode,

    required this.language,

    required this.text,

    required this.contentJson,

    required this.confidence,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'kind', required: true, includeIfNull: false)
  final ExtractedKind kind;

  @JsonKey(name: r'runId', required: true, includeIfNull: false)
  final String runId;

  @JsonKey(name: r'derivativeId', required: true, includeIfNull: true)
  final String? derivativeId;

  @JsonKey(name: r'derivativeCode', required: true, includeIfNull: true)
  final String? derivativeCode;

  @JsonKey(name: r'language', required: true, includeIfNull: true)
  final String? language;

  @JsonKey(name: r'text', required: true, includeIfNull: true)
  final String? text;

  /// Structured result (JSON text), e.g. detections.
  @JsonKey(name: r'contentJson', required: true, includeIfNull: true)
  final String? contentJson;

  @JsonKey(name: r'confidence', required: true, includeIfNull: true)
  final num? confidence;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExtractedContent &&
          other.id == id &&
          other.kind == kind &&
          other.runId == runId &&
          other.derivativeId == derivativeId &&
          other.derivativeCode == derivativeCode &&
          other.language == language &&
          other.text == text &&
          other.contentJson == contentJson &&
          other.confidence == confidence;

  @override
  int get hashCode =>
      id.hashCode +
      kind.hashCode +
      runId.hashCode +
      (derivativeId == null ? 0 : derivativeId.hashCode) +
      (derivativeCode == null ? 0 : derivativeCode.hashCode) +
      (language == null ? 0 : language.hashCode) +
      (text == null ? 0 : text.hashCode) +
      (contentJson == null ? 0 : contentJson.hashCode) +
      (confidence == null ? 0 : confidence.hashCode);

  factory ExtractedContent.fromJson(Map<String, dynamic> json) =>
      _$ExtractedContentFromJson(json);

  Map<String, dynamic> toJson() => _$ExtractedContentToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
