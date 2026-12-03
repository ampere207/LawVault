// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'correlation_list_counts.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CorrelationListCountsCWProxy {
  CorrelationListCounts suggested(int suggested);

  CorrelationListCounts uncertain(int uncertain);

  CorrelationListCounts reviewed(int reviewed);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CorrelationListCounts(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CorrelationListCounts(...).copyWith(id: 12, name: "My name")
  /// ````
  CorrelationListCounts call({int suggested, int uncertain, int reviewed});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCorrelationListCounts.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCorrelationListCounts.copyWith.fieldName(...)`
class _$CorrelationListCountsCWProxyImpl
    implements _$CorrelationListCountsCWProxy {
  const _$CorrelationListCountsCWProxyImpl(this._value);

  final CorrelationListCounts _value;

  @override
  CorrelationListCounts suggested(int suggested) => this(suggested: suggested);

  @override
  CorrelationListCounts uncertain(int uncertain) => this(uncertain: uncertain);

  @override
  CorrelationListCounts reviewed(int reviewed) => this(reviewed: reviewed);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CorrelationListCounts(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CorrelationListCounts(...).copyWith(id: 12, name: "My name")
  /// ````
  CorrelationListCounts call({
    Object? suggested = const $CopyWithPlaceholder(),
    Object? uncertain = const $CopyWithPlaceholder(),
    Object? reviewed = const $CopyWithPlaceholder(),
  }) {
    return CorrelationListCounts(
      suggested: suggested == const $CopyWithPlaceholder()
          ? _value.suggested
          // ignore: cast_nullable_to_non_nullable
          : suggested as int,
      uncertain: uncertain == const $CopyWithPlaceholder()
          ? _value.uncertain
          // ignore: cast_nullable_to_non_nullable
          : uncertain as int,
      reviewed: reviewed == const $CopyWithPlaceholder()
          ? _value.reviewed
          // ignore: cast_nullable_to_non_nullable
          : reviewed as int,
    );
  }
}

extension $CorrelationListCountsCopyWith on CorrelationListCounts {
  /// Returns a callable class that can be used as follows: `instanceOfCorrelationListCounts.copyWith(...)` or like so:`instanceOfCorrelationListCounts.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CorrelationListCountsCWProxy get copyWith =>
      _$CorrelationListCountsCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CorrelationListCounts _$CorrelationListCountsFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CorrelationListCounts', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['suggested', 'uncertain', 'reviewed']);
  final val = CorrelationListCounts(
    suggested: $checkedConvert('suggested', (v) => (v as num).toInt()),
    uncertain: $checkedConvert('uncertain', (v) => (v as num).toInt()),
    reviewed: $checkedConvert('reviewed', (v) => (v as num).toInt()),
  );
  return val;
});

Map<String, dynamic> _$CorrelationListCountsToJson(
  CorrelationListCounts instance,
) => <String, dynamic>{
  'suggested': instance.suggested,
  'uncertain': instance.uncertain,
  'reviewed': instance.reviewed,
};
