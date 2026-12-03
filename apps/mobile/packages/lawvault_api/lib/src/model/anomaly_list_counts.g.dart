// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'anomaly_list_counts.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AnomalyListCountsCWProxy {
  AnomalyListCounts open(int open);

  AnomalyListCounts reviewed(int reviewed);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AnomalyListCounts(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AnomalyListCounts(...).copyWith(id: 12, name: "My name")
  /// ````
  AnomalyListCounts call({int open, int reviewed});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfAnomalyListCounts.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfAnomalyListCounts.copyWith.fieldName(...)`
class _$AnomalyListCountsCWProxyImpl implements _$AnomalyListCountsCWProxy {
  const _$AnomalyListCountsCWProxyImpl(this._value);

  final AnomalyListCounts _value;

  @override
  AnomalyListCounts open(int open) => this(open: open);

  @override
  AnomalyListCounts reviewed(int reviewed) => this(reviewed: reviewed);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AnomalyListCounts(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AnomalyListCounts(...).copyWith(id: 12, name: "My name")
  /// ````
  AnomalyListCounts call({
    Object? open = const $CopyWithPlaceholder(),
    Object? reviewed = const $CopyWithPlaceholder(),
  }) {
    return AnomalyListCounts(
      open: open == const $CopyWithPlaceholder()
          ? _value.open
          // ignore: cast_nullable_to_non_nullable
          : open as int,
      reviewed: reviewed == const $CopyWithPlaceholder()
          ? _value.reviewed
          // ignore: cast_nullable_to_non_nullable
          : reviewed as int,
    );
  }
}

extension $AnomalyListCountsCopyWith on AnomalyListCounts {
  /// Returns a callable class that can be used as follows: `instanceOfAnomalyListCounts.copyWith(...)` or like so:`instanceOfAnomalyListCounts.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AnomalyListCountsCWProxy get copyWith =>
      _$AnomalyListCountsCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AnomalyListCounts _$AnomalyListCountsFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AnomalyListCounts', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['open', 'reviewed']);
      final val = AnomalyListCounts(
        open: $checkedConvert('open', (v) => (v as num).toInt()),
        reviewed: $checkedConvert('reviewed', (v) => (v as num).toInt()),
      );
      return val;
    });

Map<String, dynamic> _$AnomalyListCountsToJson(AnomalyListCounts instance) =>
    <String, dynamic>{'open': instance.open, 'reviewed': instance.reviewed};
