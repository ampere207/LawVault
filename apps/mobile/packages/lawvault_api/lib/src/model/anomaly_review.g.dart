// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'anomaly_review.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AnomalyReviewCWProxy {
  AnomalyReview decision(AnomalyReviewDecisionEnum decision);

  AnomalyReview note(String note);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AnomalyReview(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AnomalyReview(...).copyWith(id: 12, name: "My name")
  /// ````
  AnomalyReview call({AnomalyReviewDecisionEnum decision, String note});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfAnomalyReview.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfAnomalyReview.copyWith.fieldName(...)`
class _$AnomalyReviewCWProxyImpl implements _$AnomalyReviewCWProxy {
  const _$AnomalyReviewCWProxyImpl(this._value);

  final AnomalyReview _value;

  @override
  AnomalyReview decision(AnomalyReviewDecisionEnum decision) =>
      this(decision: decision);

  @override
  AnomalyReview note(String note) => this(note: note);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AnomalyReview(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AnomalyReview(...).copyWith(id: 12, name: "My name")
  /// ````
  AnomalyReview call({
    Object? decision = const $CopyWithPlaceholder(),
    Object? note = const $CopyWithPlaceholder(),
  }) {
    return AnomalyReview(
      decision: decision == const $CopyWithPlaceholder()
          ? _value.decision
          // ignore: cast_nullable_to_non_nullable
          : decision as AnomalyReviewDecisionEnum,
      note: note == const $CopyWithPlaceholder()
          ? _value.note
          // ignore: cast_nullable_to_non_nullable
          : note as String,
    );
  }
}

extension $AnomalyReviewCopyWith on AnomalyReview {
  /// Returns a callable class that can be used as follows: `instanceOfAnomalyReview.copyWith(...)` or like so:`instanceOfAnomalyReview.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AnomalyReviewCWProxy get copyWith => _$AnomalyReviewCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AnomalyReview _$AnomalyReviewFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AnomalyReview', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['decision', 'note']);
      final val = AnomalyReview(
        decision: $checkedConvert(
          'decision',
          (v) => $enumDecode(_$AnomalyReviewDecisionEnumEnumMap, v),
        ),
        note: $checkedConvert('note', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$AnomalyReviewToJson(AnomalyReview instance) =>
    <String, dynamic>{
      'decision': _$AnomalyReviewDecisionEnumEnumMap[instance.decision]!,
      'note': instance.note,
    };

const _$AnomalyReviewDecisionEnumEnumMap = {
  AnomalyReviewDecisionEnum.DISMISS: 'DISMISS',
  AnomalyReviewDecisionEnum.ESCALATE: 'ESCALATE',
  AnomalyReviewDecisionEnum.CONFIRM: 'CONFIRM',
};
