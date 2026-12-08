// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'resilience_dashboard_intervals.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ResilienceDashboardIntervalsCWProxy {
  ResilienceDashboardIntervals availabilitySeconds(int availabilitySeconds);

  ResilienceDashboardIntervals integritySeconds(int integritySeconds);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ResilienceDashboardIntervals(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ResilienceDashboardIntervals(...).copyWith(id: 12, name: "My name")
  /// ````
  ResilienceDashboardIntervals call({
    int availabilitySeconds,
    int integritySeconds,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfResilienceDashboardIntervals.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfResilienceDashboardIntervals.copyWith.fieldName(...)`
class _$ResilienceDashboardIntervalsCWProxyImpl
    implements _$ResilienceDashboardIntervalsCWProxy {
  const _$ResilienceDashboardIntervalsCWProxyImpl(this._value);

  final ResilienceDashboardIntervals _value;

  @override
  ResilienceDashboardIntervals availabilitySeconds(int availabilitySeconds) =>
      this(availabilitySeconds: availabilitySeconds);

  @override
  ResilienceDashboardIntervals integritySeconds(int integritySeconds) =>
      this(integritySeconds: integritySeconds);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ResilienceDashboardIntervals(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ResilienceDashboardIntervals(...).copyWith(id: 12, name: "My name")
  /// ````
  ResilienceDashboardIntervals call({
    Object? availabilitySeconds = const $CopyWithPlaceholder(),
    Object? integritySeconds = const $CopyWithPlaceholder(),
  }) {
    return ResilienceDashboardIntervals(
      availabilitySeconds: availabilitySeconds == const $CopyWithPlaceholder()
          ? _value.availabilitySeconds
          // ignore: cast_nullable_to_non_nullable
          : availabilitySeconds as int,
      integritySeconds: integritySeconds == const $CopyWithPlaceholder()
          ? _value.integritySeconds
          // ignore: cast_nullable_to_non_nullable
          : integritySeconds as int,
    );
  }
}

extension $ResilienceDashboardIntervalsCopyWith
    on ResilienceDashboardIntervals {
  /// Returns a callable class that can be used as follows: `instanceOfResilienceDashboardIntervals.copyWith(...)` or like so:`instanceOfResilienceDashboardIntervals.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ResilienceDashboardIntervalsCWProxy get copyWith =>
      _$ResilienceDashboardIntervalsCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ResilienceDashboardIntervals _$ResilienceDashboardIntervalsFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ResilienceDashboardIntervals', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['availabilitySeconds', 'integritySeconds'],
  );
  final val = ResilienceDashboardIntervals(
    availabilitySeconds: $checkedConvert(
      'availabilitySeconds',
      (v) => (v as num).toInt(),
    ),
    integritySeconds: $checkedConvert(
      'integritySeconds',
      (v) => (v as num).toInt(),
    ),
  );
  return val;
});

Map<String, dynamic> _$ResilienceDashboardIntervalsToJson(
  ResilienceDashboardIntervals instance,
) => <String, dynamic>{
  'availabilitySeconds': instance.availabilitySeconds,
  'integritySeconds': instance.integritySeconds,
};
