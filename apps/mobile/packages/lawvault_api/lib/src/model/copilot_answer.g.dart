// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'copilot_answer.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CopilotAnswerCWProxy {
  CopilotAnswer intent(CopilotIntent intent);

  CopilotAnswer segments(List<CopilotSegment> segments);

  CopilotAnswer citations(List<CopilotCitation> citations);

  CopilotAnswer actions(List<CopilotAction> actions);

  CopilotAnswer notFound(bool notFound);

  CopilotAnswer legal(bool legal);

  CopilotAnswer engine(CopilotAnswerEngineEnum engine);

  CopilotAnswer model(String model);

  CopilotAnswer external_(bool external_);

  CopilotAnswer dropped(int dropped);

  CopilotAnswer latencyMs(int latencyMs);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CopilotAnswer(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CopilotAnswer(...).copyWith(id: 12, name: "My name")
  /// ````
  CopilotAnswer call({
    CopilotIntent intent,
    List<CopilotSegment> segments,
    List<CopilotCitation> citations,
    List<CopilotAction> actions,
    bool notFound,
    bool legal,
    CopilotAnswerEngineEnum engine,
    String model,
    bool external_,
    int dropped,
    int latencyMs,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCopilotAnswer.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCopilotAnswer.copyWith.fieldName(...)`
class _$CopilotAnswerCWProxyImpl implements _$CopilotAnswerCWProxy {
  const _$CopilotAnswerCWProxyImpl(this._value);

  final CopilotAnswer _value;

  @override
  CopilotAnswer intent(CopilotIntent intent) => this(intent: intent);

  @override
  CopilotAnswer segments(List<CopilotSegment> segments) =>
      this(segments: segments);

  @override
  CopilotAnswer citations(List<CopilotCitation> citations) =>
      this(citations: citations);

  @override
  CopilotAnswer actions(List<CopilotAction> actions) => this(actions: actions);

  @override
  CopilotAnswer notFound(bool notFound) => this(notFound: notFound);

  @override
  CopilotAnswer legal(bool legal) => this(legal: legal);

  @override
  CopilotAnswer engine(CopilotAnswerEngineEnum engine) => this(engine: engine);

  @override
  CopilotAnswer model(String model) => this(model: model);

  @override
  CopilotAnswer external_(bool external_) => this(external_: external_);

  @override
  CopilotAnswer dropped(int dropped) => this(dropped: dropped);

  @override
  CopilotAnswer latencyMs(int latencyMs) => this(latencyMs: latencyMs);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CopilotAnswer(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CopilotAnswer(...).copyWith(id: 12, name: "My name")
  /// ````
  CopilotAnswer call({
    Object? intent = const $CopyWithPlaceholder(),
    Object? segments = const $CopyWithPlaceholder(),
    Object? citations = const $CopyWithPlaceholder(),
    Object? actions = const $CopyWithPlaceholder(),
    Object? notFound = const $CopyWithPlaceholder(),
    Object? legal = const $CopyWithPlaceholder(),
    Object? engine = const $CopyWithPlaceholder(),
    Object? model = const $CopyWithPlaceholder(),
    Object? external_ = const $CopyWithPlaceholder(),
    Object? dropped = const $CopyWithPlaceholder(),
    Object? latencyMs = const $CopyWithPlaceholder(),
  }) {
    return CopilotAnswer(
      intent: intent == const $CopyWithPlaceholder()
          ? _value.intent
          // ignore: cast_nullable_to_non_nullable
          : intent as CopilotIntent,
      segments: segments == const $CopyWithPlaceholder()
          ? _value.segments
          // ignore: cast_nullable_to_non_nullable
          : segments as List<CopilotSegment>,
      citations: citations == const $CopyWithPlaceholder()
          ? _value.citations
          // ignore: cast_nullable_to_non_nullable
          : citations as List<CopilotCitation>,
      actions: actions == const $CopyWithPlaceholder()
          ? _value.actions
          // ignore: cast_nullable_to_non_nullable
          : actions as List<CopilotAction>,
      notFound: notFound == const $CopyWithPlaceholder()
          ? _value.notFound
          // ignore: cast_nullable_to_non_nullable
          : notFound as bool,
      legal: legal == const $CopyWithPlaceholder()
          ? _value.legal
          // ignore: cast_nullable_to_non_nullable
          : legal as bool,
      engine: engine == const $CopyWithPlaceholder()
          ? _value.engine
          // ignore: cast_nullable_to_non_nullable
          : engine as CopilotAnswerEngineEnum,
      model: model == const $CopyWithPlaceholder()
          ? _value.model
          // ignore: cast_nullable_to_non_nullable
          : model as String,
      external_: external_ == const $CopyWithPlaceholder()
          ? _value.external_
          // ignore: cast_nullable_to_non_nullable
          : external_ as bool,
      dropped: dropped == const $CopyWithPlaceholder()
          ? _value.dropped
          // ignore: cast_nullable_to_non_nullable
          : dropped as int,
      latencyMs: latencyMs == const $CopyWithPlaceholder()
          ? _value.latencyMs
          // ignore: cast_nullable_to_non_nullable
          : latencyMs as int,
    );
  }
}

extension $CopilotAnswerCopyWith on CopilotAnswer {
  /// Returns a callable class that can be used as follows: `instanceOfCopilotAnswer.copyWith(...)` or like so:`instanceOfCopilotAnswer.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CopilotAnswerCWProxy get copyWith => _$CopilotAnswerCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CopilotAnswer _$CopilotAnswerFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CopilotAnswer', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'intent',
          'segments',
          'citations',
          'actions',
          'notFound',
          'legal',
          'engine',
          'model',
          'external',
          'dropped',
          'latencyMs',
        ],
      );
      final val = CopilotAnswer(
        intent: $checkedConvert(
          'intent',
          (v) => $enumDecode(_$CopilotIntentEnumMap, v),
        ),
        segments: $checkedConvert(
          'segments',
          (v) => (v as List<dynamic>)
              .map((e) => CopilotSegment.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        citations: $checkedConvert(
          'citations',
          (v) => (v as List<dynamic>)
              .map((e) => CopilotCitation.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        actions: $checkedConvert(
          'actions',
          (v) => (v as List<dynamic>)
              .map((e) => CopilotAction.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        notFound: $checkedConvert('notFound', (v) => v as bool),
        legal: $checkedConvert('legal', (v) => v as bool),
        engine: $checkedConvert(
          'engine',
          (v) => $enumDecode(_$CopilotAnswerEngineEnumEnumMap, v),
        ),
        model: $checkedConvert('model', (v) => v as String),
        external_: $checkedConvert('external', (v) => v as bool),
        dropped: $checkedConvert('dropped', (v) => (v as num).toInt()),
        latencyMs: $checkedConvert('latencyMs', (v) => (v as num).toInt()),
      );
      return val;
    }, fieldKeyMap: const {'external_': 'external'});

Map<String, dynamic> _$CopilotAnswerToJson(CopilotAnswer instance) =>
    <String, dynamic>{
      'intent': _$CopilotIntentEnumMap[instance.intent]!,
      'segments': instance.segments.map((e) => e.toJson()).toList(),
      'citations': instance.citations.map((e) => e.toJson()).toList(),
      'actions': instance.actions.map((e) => e.toJson()).toList(),
      'notFound': instance.notFound,
      'legal': instance.legal,
      'engine': _$CopilotAnswerEngineEnumEnumMap[instance.engine]!,
      'model': instance.model,
      'external': instance.external_,
      'dropped': instance.dropped,
      'latencyMs': instance.latencyMs,
    };

const _$CopilotIntentEnumMap = {
  CopilotIntent.BRIEFING: 'BRIEFING',
  CopilotIntent.QA: 'QA',
  CopilotIntent.EXPLAIN: 'EXPLAIN',
  CopilotIntent.PLAN: 'PLAN',
  CopilotIntent.LEGAL: 'LEGAL',
  CopilotIntent.DRAFT: 'DRAFT',
  CopilotIntent.OUT_OF_SCOPE: 'OUT_OF_SCOPE',
};

const _$CopilotAnswerEngineEnumEnumMap = {
  CopilotAnswerEngineEnum.OLLAMA: 'OLLAMA',
  CopilotAnswerEngineEnum.ANTHROPIC: 'ANTHROPIC',
  CopilotAnswerEngineEnum.EXTRACTIVE: 'EXTRACTIVE',
};
