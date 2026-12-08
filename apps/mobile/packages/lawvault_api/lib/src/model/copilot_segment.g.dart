// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'copilot_segment.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CopilotSegmentCWProxy {
  CopilotSegment text(String text);

  CopilotSegment truth(CopilotTruth truth);

  CopilotSegment citations(List<String> citations);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CopilotSegment(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CopilotSegment(...).copyWith(id: 12, name: "My name")
  /// ````
  CopilotSegment call({
    String text,
    CopilotTruth truth,
    List<String> citations,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCopilotSegment.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCopilotSegment.copyWith.fieldName(...)`
class _$CopilotSegmentCWProxyImpl implements _$CopilotSegmentCWProxy {
  const _$CopilotSegmentCWProxyImpl(this._value);

  final CopilotSegment _value;

  @override
  CopilotSegment text(String text) => this(text: text);

  @override
  CopilotSegment truth(CopilotTruth truth) => this(truth: truth);

  @override
  CopilotSegment citations(List<String> citations) =>
      this(citations: citations);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CopilotSegment(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CopilotSegment(...).copyWith(id: 12, name: "My name")
  /// ````
  CopilotSegment call({
    Object? text = const $CopyWithPlaceholder(),
    Object? truth = const $CopyWithPlaceholder(),
    Object? citations = const $CopyWithPlaceholder(),
  }) {
    return CopilotSegment(
      text: text == const $CopyWithPlaceholder()
          ? _value.text
          // ignore: cast_nullable_to_non_nullable
          : text as String,
      truth: truth == const $CopyWithPlaceholder()
          ? _value.truth
          // ignore: cast_nullable_to_non_nullable
          : truth as CopilotTruth,
      citations: citations == const $CopyWithPlaceholder()
          ? _value.citations
          // ignore: cast_nullable_to_non_nullable
          : citations as List<String>,
    );
  }
}

extension $CopilotSegmentCopyWith on CopilotSegment {
  /// Returns a callable class that can be used as follows: `instanceOfCopilotSegment.copyWith(...)` or like so:`instanceOfCopilotSegment.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CopilotSegmentCWProxy get copyWith => _$CopilotSegmentCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CopilotSegment _$CopilotSegmentFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CopilotSegment', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['text', 'truth', 'citations']);
      final val = CopilotSegment(
        text: $checkedConvert('text', (v) => v as String),
        truth: $checkedConvert(
          'truth',
          (v) => $enumDecode(_$CopilotTruthEnumMap, v),
        ),
        citations: $checkedConvert(
          'citations',
          (v) => (v as List<dynamic>).map((e) => e as String).toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$CopilotSegmentToJson(CopilotSegment instance) =>
    <String, dynamic>{
      'text': instance.text,
      'truth': _$CopilotTruthEnumMap[instance.truth]!,
      'citations': instance.citations,
    };

const _$CopilotTruthEnumMap = {
  CopilotTruth.FACT: 'FACT',
  CopilotTruth.INFERENCE: 'INFERENCE',
  CopilotTruth.SUGGESTION: 'SUGGESTION',
};
