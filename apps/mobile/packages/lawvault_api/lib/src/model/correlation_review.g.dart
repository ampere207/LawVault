// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'correlation_review.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CorrelationReviewCWProxy {
  CorrelationReview decision(CorrelationReviewDecisionEnum decision);

  CorrelationReview correctedRelation(CorrelationRelation? correctedRelation);

  CorrelationReview note(String? note);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CorrelationReview(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CorrelationReview(...).copyWith(id: 12, name: "My name")
  /// ````
  CorrelationReview call({
    CorrelationReviewDecisionEnum decision,
    CorrelationRelation? correctedRelation,
    String? note,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCorrelationReview.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCorrelationReview.copyWith.fieldName(...)`
class _$CorrelationReviewCWProxyImpl implements _$CorrelationReviewCWProxy {
  const _$CorrelationReviewCWProxyImpl(this._value);

  final CorrelationReview _value;

  @override
  CorrelationReview decision(CorrelationReviewDecisionEnum decision) =>
      this(decision: decision);

  @override
  CorrelationReview correctedRelation(CorrelationRelation? correctedRelation) =>
      this(correctedRelation: correctedRelation);

  @override
  CorrelationReview note(String? note) => this(note: note);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CorrelationReview(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CorrelationReview(...).copyWith(id: 12, name: "My name")
  /// ````
  CorrelationReview call({
    Object? decision = const $CopyWithPlaceholder(),
    Object? correctedRelation = const $CopyWithPlaceholder(),
    Object? note = const $CopyWithPlaceholder(),
  }) {
    return CorrelationReview(
      decision: decision == const $CopyWithPlaceholder()
          ? _value.decision
          // ignore: cast_nullable_to_non_nullable
          : decision as CorrelationReviewDecisionEnum,
      correctedRelation: correctedRelation == const $CopyWithPlaceholder()
          ? _value.correctedRelation
          // ignore: cast_nullable_to_non_nullable
          : correctedRelation as CorrelationRelation?,
      note: note == const $CopyWithPlaceholder()
          ? _value.note
          // ignore: cast_nullable_to_non_nullable
          : note as String?,
    );
  }
}

extension $CorrelationReviewCopyWith on CorrelationReview {
  /// Returns a callable class that can be used as follows: `instanceOfCorrelationReview.copyWith(...)` or like so:`instanceOfCorrelationReview.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CorrelationReviewCWProxy get copyWith =>
      _$CorrelationReviewCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CorrelationReview _$CorrelationReviewFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CorrelationReview', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['decision']);
      final val = CorrelationReview(
        decision: $checkedConvert(
          'decision',
          (v) => $enumDecode(_$CorrelationReviewDecisionEnumEnumMap, v),
        ),
        correctedRelation: $checkedConvert(
          'correctedRelation',
          (v) => $enumDecodeNullable(_$CorrelationRelationEnumMap, v),
        ),
        note: $checkedConvert('note', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$CorrelationReviewToJson(CorrelationReview instance) =>
    <String, dynamic>{
      'decision': _$CorrelationReviewDecisionEnumEnumMap[instance.decision]!,
      'correctedRelation':
          ?_$CorrelationRelationEnumMap[instance.correctedRelation],
      'note': ?instance.note,
    };

const _$CorrelationReviewDecisionEnumEnumMap = {
  CorrelationReviewDecisionEnum.CONFIRM: 'CONFIRM',
  CorrelationReviewDecisionEnum.REJECT: 'REJECT',
  CorrelationReviewDecisionEnum.INCONCLUSIVE: 'INCONCLUSIVE',
};

const _$CorrelationRelationEnumMap = {
  CorrelationRelation.DUPLICATE: 'DUPLICATE',
  CorrelationRelation.RELATED: 'RELATED',
  CorrelationRelation.SUPPLEMENTARY: 'SUPPLEMENTARY',
  CorrelationRelation.UNRELATED: 'UNRELATED',
};
