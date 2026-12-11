// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'alert_list.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AlertListCWProxy {
  AlertList items(List<Alert> items);

  AlertList counts(AlertListCounts counts);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AlertList(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AlertList(...).copyWith(id: 12, name: "My name")
  /// ````
  AlertList call({List<Alert> items, AlertListCounts counts});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfAlertList.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfAlertList.copyWith.fieldName(...)`
class _$AlertListCWProxyImpl implements _$AlertListCWProxy {
  const _$AlertListCWProxyImpl(this._value);

  final AlertList _value;

  @override
  AlertList items(List<Alert> items) => this(items: items);

  @override
  AlertList counts(AlertListCounts counts) => this(counts: counts);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AlertList(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AlertList(...).copyWith(id: 12, name: "My name")
  /// ````
  AlertList call({
    Object? items = const $CopyWithPlaceholder(),
    Object? counts = const $CopyWithPlaceholder(),
  }) {
    return AlertList(
      items: items == const $CopyWithPlaceholder()
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<Alert>,
      counts: counts == const $CopyWithPlaceholder()
          ? _value.counts
          // ignore: cast_nullable_to_non_nullable
          : counts as AlertListCounts,
    );
  }
}

extension $AlertListCopyWith on AlertList {
  /// Returns a callable class that can be used as follows: `instanceOfAlertList.copyWith(...)` or like so:`instanceOfAlertList.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AlertListCWProxy get copyWith => _$AlertListCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AlertList _$AlertListFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AlertList', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['items', 'counts']);
      final val = AlertList(
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map((e) => Alert.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        counts: $checkedConvert(
          'counts',
          (v) => AlertListCounts.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$AlertListToJson(AlertList instance) => <String, dynamic>{
  'items': instance.items.map((e) => e.toJson()).toList(),
  'counts': instance.counts.toJson(),
};
