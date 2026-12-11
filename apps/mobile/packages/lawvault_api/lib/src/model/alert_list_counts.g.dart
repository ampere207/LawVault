// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'alert_list_counts.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AlertListCountsCWProxy {
  AlertListCounts open(int open);

  AlertListCounts openHigh(int openHigh);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AlertListCounts(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AlertListCounts(...).copyWith(id: 12, name: "My name")
  /// ````
  AlertListCounts call({int open, int openHigh});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfAlertListCounts.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfAlertListCounts.copyWith.fieldName(...)`
class _$AlertListCountsCWProxyImpl implements _$AlertListCountsCWProxy {
  const _$AlertListCountsCWProxyImpl(this._value);

  final AlertListCounts _value;

  @override
  AlertListCounts open(int open) => this(open: open);

  @override
  AlertListCounts openHigh(int openHigh) => this(openHigh: openHigh);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AlertListCounts(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AlertListCounts(...).copyWith(id: 12, name: "My name")
  /// ````
  AlertListCounts call({
    Object? open = const $CopyWithPlaceholder(),
    Object? openHigh = const $CopyWithPlaceholder(),
  }) {
    return AlertListCounts(
      open: open == const $CopyWithPlaceholder()
          ? _value.open
          // ignore: cast_nullable_to_non_nullable
          : open as int,
      openHigh: openHigh == const $CopyWithPlaceholder()
          ? _value.openHigh
          // ignore: cast_nullable_to_non_nullable
          : openHigh as int,
    );
  }
}

extension $AlertListCountsCopyWith on AlertListCounts {
  /// Returns a callable class that can be used as follows: `instanceOfAlertListCounts.copyWith(...)` or like so:`instanceOfAlertListCounts.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AlertListCountsCWProxy get copyWith => _$AlertListCountsCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AlertListCounts _$AlertListCountsFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AlertListCounts', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['open', 'openHigh']);
      final val = AlertListCounts(
        open: $checkedConvert('open', (v) => (v as num).toInt()),
        openHigh: $checkedConvert('openHigh', (v) => (v as num).toInt()),
      );
      return val;
    });

Map<String, dynamic> _$AlertListCountsToJson(AlertListCounts instance) =>
    <String, dynamic>{'open': instance.open, 'openHigh': instance.openHigh};
