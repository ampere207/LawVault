// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'custody_result.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CustodyResultCWProxy {
  CustodyResult outcome(CustodyResultOutcomeEnum outcome);

  CustodyResult timeline(CustodyTimeline timeline);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CustodyResult(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CustodyResult(...).copyWith(id: 12, name: "My name")
  /// ````
  CustodyResult call({
    CustodyResultOutcomeEnum outcome,
    CustodyTimeline timeline,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCustodyResult.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCustodyResult.copyWith.fieldName(...)`
class _$CustodyResultCWProxyImpl implements _$CustodyResultCWProxy {
  const _$CustodyResultCWProxyImpl(this._value);

  final CustodyResult _value;

  @override
  CustodyResult outcome(CustodyResultOutcomeEnum outcome) =>
      this(outcome: outcome);

  @override
  CustodyResult timeline(CustodyTimeline timeline) => this(timeline: timeline);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CustodyResult(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CustodyResult(...).copyWith(id: 12, name: "My name")
  /// ````
  CustodyResult call({
    Object? outcome = const $CopyWithPlaceholder(),
    Object? timeline = const $CopyWithPlaceholder(),
  }) {
    return CustodyResult(
      outcome: outcome == const $CopyWithPlaceholder()
          ? _value.outcome
          // ignore: cast_nullable_to_non_nullable
          : outcome as CustodyResultOutcomeEnum,
      timeline: timeline == const $CopyWithPlaceholder()
          ? _value.timeline
          // ignore: cast_nullable_to_non_nullable
          : timeline as CustodyTimeline,
    );
  }
}

extension $CustodyResultCopyWith on CustodyResult {
  /// Returns a callable class that can be used as follows: `instanceOfCustodyResult.copyWith(...)` or like so:`instanceOfCustodyResult.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CustodyResultCWProxy get copyWith => _$CustodyResultCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustodyResult _$CustodyResultFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CustodyResult', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['outcome', 'timeline']);
      final val = CustodyResult(
        outcome: $checkedConvert(
          'outcome',
          (v) => $enumDecode(_$CustodyResultOutcomeEnumEnumMap, v),
        ),
        timeline: $checkedConvert(
          'timeline',
          (v) => CustodyTimeline.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$CustodyResultToJson(CustodyResult instance) =>
    <String, dynamic>{
      'outcome': _$CustodyResultOutcomeEnumEnumMap[instance.outcome]!,
      'timeline': instance.timeline.toJson(),
    };

const _$CustodyResultOutcomeEnumEnumMap = {
  CustodyResultOutcomeEnum.COMMITTED: 'COMMITTED',
  CustodyResultOutcomeEnum.QUEUED: 'QUEUED',
};
