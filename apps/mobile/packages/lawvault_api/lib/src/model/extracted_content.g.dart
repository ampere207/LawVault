// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'extracted_content.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ExtractedContentCWProxy {
  ExtractedContent id(String id);

  ExtractedContent kind(ExtractedKind kind);

  ExtractedContent runId(String runId);

  ExtractedContent derivativeId(String? derivativeId);

  ExtractedContent derivativeCode(String? derivativeCode);

  ExtractedContent language(String? language);

  ExtractedContent text(String? text);

  ExtractedContent contentJson(String? contentJson);

  ExtractedContent confidence(num? confidence);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ExtractedContent(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ExtractedContent(...).copyWith(id: 12, name: "My name")
  /// ````
  ExtractedContent call({
    String id,
    ExtractedKind kind,
    String runId,
    String? derivativeId,
    String? derivativeCode,
    String? language,
    String? text,
    String? contentJson,
    num? confidence,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfExtractedContent.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfExtractedContent.copyWith.fieldName(...)`
class _$ExtractedContentCWProxyImpl implements _$ExtractedContentCWProxy {
  const _$ExtractedContentCWProxyImpl(this._value);

  final ExtractedContent _value;

  @override
  ExtractedContent id(String id) => this(id: id);

  @override
  ExtractedContent kind(ExtractedKind kind) => this(kind: kind);

  @override
  ExtractedContent runId(String runId) => this(runId: runId);

  @override
  ExtractedContent derivativeId(String? derivativeId) =>
      this(derivativeId: derivativeId);

  @override
  ExtractedContent derivativeCode(String? derivativeCode) =>
      this(derivativeCode: derivativeCode);

  @override
  ExtractedContent language(String? language) => this(language: language);

  @override
  ExtractedContent text(String? text) => this(text: text);

  @override
  ExtractedContent contentJson(String? contentJson) =>
      this(contentJson: contentJson);

  @override
  ExtractedContent confidence(num? confidence) => this(confidence: confidence);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ExtractedContent(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ExtractedContent(...).copyWith(id: 12, name: "My name")
  /// ````
  ExtractedContent call({
    Object? id = const $CopyWithPlaceholder(),
    Object? kind = const $CopyWithPlaceholder(),
    Object? runId = const $CopyWithPlaceholder(),
    Object? derivativeId = const $CopyWithPlaceholder(),
    Object? derivativeCode = const $CopyWithPlaceholder(),
    Object? language = const $CopyWithPlaceholder(),
    Object? text = const $CopyWithPlaceholder(),
    Object? contentJson = const $CopyWithPlaceholder(),
    Object? confidence = const $CopyWithPlaceholder(),
  }) {
    return ExtractedContent(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      kind: kind == const $CopyWithPlaceholder()
          ? _value.kind
          // ignore: cast_nullable_to_non_nullable
          : kind as ExtractedKind,
      runId: runId == const $CopyWithPlaceholder()
          ? _value.runId
          // ignore: cast_nullable_to_non_nullable
          : runId as String,
      derivativeId: derivativeId == const $CopyWithPlaceholder()
          ? _value.derivativeId
          // ignore: cast_nullable_to_non_nullable
          : derivativeId as String?,
      derivativeCode: derivativeCode == const $CopyWithPlaceholder()
          ? _value.derivativeCode
          // ignore: cast_nullable_to_non_nullable
          : derivativeCode as String?,
      language: language == const $CopyWithPlaceholder()
          ? _value.language
          // ignore: cast_nullable_to_non_nullable
          : language as String?,
      text: text == const $CopyWithPlaceholder()
          ? _value.text
          // ignore: cast_nullable_to_non_nullable
          : text as String?,
      contentJson: contentJson == const $CopyWithPlaceholder()
          ? _value.contentJson
          // ignore: cast_nullable_to_non_nullable
          : contentJson as String?,
      confidence: confidence == const $CopyWithPlaceholder()
          ? _value.confidence
          // ignore: cast_nullable_to_non_nullable
          : confidence as num?,
    );
  }
}

extension $ExtractedContentCopyWith on ExtractedContent {
  /// Returns a callable class that can be used as follows: `instanceOfExtractedContent.copyWith(...)` or like so:`instanceOfExtractedContent.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ExtractedContentCWProxy get copyWith => _$ExtractedContentCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ExtractedContent _$ExtractedContentFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ExtractedContent', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'kind',
          'runId',
          'derivativeId',
          'derivativeCode',
          'language',
          'text',
          'contentJson',
          'confidence',
        ],
      );
      final val = ExtractedContent(
        id: $checkedConvert('id', (v) => v as String),
        kind: $checkedConvert(
          'kind',
          (v) => $enumDecode(_$ExtractedKindEnumMap, v),
        ),
        runId: $checkedConvert('runId', (v) => v as String),
        derivativeId: $checkedConvert('derivativeId', (v) => v as String?),
        derivativeCode: $checkedConvert('derivativeCode', (v) => v as String?),
        language: $checkedConvert('language', (v) => v as String?),
        text: $checkedConvert('text', (v) => v as String?),
        contentJson: $checkedConvert('contentJson', (v) => v as String?),
        confidence: $checkedConvert('confidence', (v) => v as num?),
      );
      return val;
    });

Map<String, dynamic> _$ExtractedContentToJson(ExtractedContent instance) =>
    <String, dynamic>{
      'id': instance.id,
      'kind': _$ExtractedKindEnumMap[instance.kind]!,
      'runId': instance.runId,
      'derivativeId': instance.derivativeId,
      'derivativeCode': instance.derivativeCode,
      'language': instance.language,
      'text': instance.text,
      'contentJson': instance.contentJson,
      'confidence': instance.confidence,
    };

const _$ExtractedKindEnumMap = {
  ExtractedKind.OCR_TEXT: 'OCR_TEXT',
  ExtractedKind.TRANSCRIPT: 'TRANSCRIPT',
  ExtractedKind.OBJECTS: 'OBJECTS',
  ExtractedKind.PLATES: 'PLATES',
  ExtractedKind.KEYFRAMES: 'KEYFRAMES',
  ExtractedKind.EXIF: 'EXIF',
  ExtractedKind.DOC_META: 'DOC_META',
  ExtractedKind.DOC_TEXT: 'DOC_TEXT',
  ExtractedKind.ENTITIES: 'ENTITIES',
  ExtractedKind.PHASH: 'PHASH',
  ExtractedKind.ELA: 'ELA',
  ExtractedKind.MEDIA_INFO: 'MEDIA_INFO',
};
