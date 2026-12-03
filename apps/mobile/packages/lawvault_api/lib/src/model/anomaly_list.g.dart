// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'anomaly_list.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AnomalyListCWProxy {
  AnomalyList items(List<Anomaly> items);

  AnomalyList counts(AnomalyListCounts counts);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AnomalyList(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AnomalyList(...).copyWith(id: 12, name: "My name")
  /// ````
  AnomalyList call({List<Anomaly> items, AnomalyListCounts counts});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfAnomalyList.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfAnomalyList.copyWith.fieldName(...)`
class _$AnomalyListCWProxyImpl implements _$AnomalyListCWProxy {
  const _$AnomalyListCWProxyImpl(this._value);

  final AnomalyList _value;

  @override
  AnomalyList items(List<Anomaly> items) => this(items: items);

  @override
  AnomalyList counts(AnomalyListCounts counts) => this(counts: counts);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AnomalyList(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AnomalyList(...).copyWith(id: 12, name: "My name")
  /// ````
  AnomalyList call({
    Object? items = const $CopyWithPlaceholder(),
    Object? counts = const $CopyWithPlaceholder(),
  }) {
    return AnomalyList(
      items: items == const $CopyWithPlaceholder()
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<Anomaly>,
      counts: counts == const $CopyWithPlaceholder()
          ? _value.counts
          // ignore: cast_nullable_to_non_nullable
          : counts as AnomalyListCounts,
    );
  }
}

extension $AnomalyListCopyWith on AnomalyList {
  /// Returns a callable class that can be used as follows: `instanceOfAnomalyList.copyWith(...)` or like so:`instanceOfAnomalyList.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AnomalyListCWProxy get copyWith => _$AnomalyListCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AnomalyList _$AnomalyListFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AnomalyList', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['items', 'counts']);
      final val = AnomalyList(
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map((e) => Anomaly.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        counts: $checkedConvert(
          'counts',
          (v) => AnomalyListCounts.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$AnomalyListToJson(AnomalyList instance) =>
    <String, dynamic>{
      'items': instance.items.map((e) => e.toJson()).toList(),
      'counts': instance.counts.toJson(),
    };
