// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'resilience_dashboard.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ResilienceDashboardCWProxy {
  ResilienceDashboard grid(List<ResilienceDashboardGridInner> grid);

  ResilienceDashboard lastAvailabilityScan(
    ResilienceScan? lastAvailabilityScan,
  );

  ResilienceDashboard lastIntegrityScan(ResilienceScan? lastIntegrityScan);

  ResilienceDashboard intervals(ResilienceDashboardIntervals intervals);

  ResilienceDashboard problems(List<StoredCopy> problems);

  ResilienceDashboard recoveries(List<Recovery> recoveries);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ResilienceDashboard(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ResilienceDashboard(...).copyWith(id: 12, name: "My name")
  /// ````
  ResilienceDashboard call({
    List<ResilienceDashboardGridInner> grid,
    ResilienceScan? lastAvailabilityScan,
    ResilienceScan? lastIntegrityScan,
    ResilienceDashboardIntervals intervals,
    List<StoredCopy> problems,
    List<Recovery> recoveries,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfResilienceDashboard.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfResilienceDashboard.copyWith.fieldName(...)`
class _$ResilienceDashboardCWProxyImpl implements _$ResilienceDashboardCWProxy {
  const _$ResilienceDashboardCWProxyImpl(this._value);

  final ResilienceDashboard _value;

  @override
  ResilienceDashboard grid(List<ResilienceDashboardGridInner> grid) =>
      this(grid: grid);

  @override
  ResilienceDashboard lastAvailabilityScan(
    ResilienceScan? lastAvailabilityScan,
  ) => this(lastAvailabilityScan: lastAvailabilityScan);

  @override
  ResilienceDashboard lastIntegrityScan(ResilienceScan? lastIntegrityScan) =>
      this(lastIntegrityScan: lastIntegrityScan);

  @override
  ResilienceDashboard intervals(ResilienceDashboardIntervals intervals) =>
      this(intervals: intervals);

  @override
  ResilienceDashboard problems(List<StoredCopy> problems) =>
      this(problems: problems);

  @override
  ResilienceDashboard recoveries(List<Recovery> recoveries) =>
      this(recoveries: recoveries);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ResilienceDashboard(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ResilienceDashboard(...).copyWith(id: 12, name: "My name")
  /// ````
  ResilienceDashboard call({
    Object? grid = const $CopyWithPlaceholder(),
    Object? lastAvailabilityScan = const $CopyWithPlaceholder(),
    Object? lastIntegrityScan = const $CopyWithPlaceholder(),
    Object? intervals = const $CopyWithPlaceholder(),
    Object? problems = const $CopyWithPlaceholder(),
    Object? recoveries = const $CopyWithPlaceholder(),
  }) {
    return ResilienceDashboard(
      grid: grid == const $CopyWithPlaceholder()
          ? _value.grid
          // ignore: cast_nullable_to_non_nullable
          : grid as List<ResilienceDashboardGridInner>,
      lastAvailabilityScan: lastAvailabilityScan == const $CopyWithPlaceholder()
          ? _value.lastAvailabilityScan
          // ignore: cast_nullable_to_non_nullable
          : lastAvailabilityScan as ResilienceScan?,
      lastIntegrityScan: lastIntegrityScan == const $CopyWithPlaceholder()
          ? _value.lastIntegrityScan
          // ignore: cast_nullable_to_non_nullable
          : lastIntegrityScan as ResilienceScan?,
      intervals: intervals == const $CopyWithPlaceholder()
          ? _value.intervals
          // ignore: cast_nullable_to_non_nullable
          : intervals as ResilienceDashboardIntervals,
      problems: problems == const $CopyWithPlaceholder()
          ? _value.problems
          // ignore: cast_nullable_to_non_nullable
          : problems as List<StoredCopy>,
      recoveries: recoveries == const $CopyWithPlaceholder()
          ? _value.recoveries
          // ignore: cast_nullable_to_non_nullable
          : recoveries as List<Recovery>,
    );
  }
}

extension $ResilienceDashboardCopyWith on ResilienceDashboard {
  /// Returns a callable class that can be used as follows: `instanceOfResilienceDashboard.copyWith(...)` or like so:`instanceOfResilienceDashboard.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ResilienceDashboardCWProxy get copyWith =>
      _$ResilienceDashboardCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ResilienceDashboard _$ResilienceDashboardFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ResilienceDashboard', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'grid',
      'lastAvailabilityScan',
      'lastIntegrityScan',
      'intervals',
      'problems',
      'recoveries',
    ],
  );
  final val = ResilienceDashboard(
    grid: $checkedConvert(
      'grid',
      (v) => (v as List<dynamic>)
          .map(
            (e) => ResilienceDashboardGridInner.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList(),
    ),
    lastAvailabilityScan: $checkedConvert(
      'lastAvailabilityScan',
      (v) =>
          v == null ? null : ResilienceScan.fromJson(v as Map<String, dynamic>),
    ),
    lastIntegrityScan: $checkedConvert(
      'lastIntegrityScan',
      (v) =>
          v == null ? null : ResilienceScan.fromJson(v as Map<String, dynamic>),
    ),
    intervals: $checkedConvert(
      'intervals',
      (v) => ResilienceDashboardIntervals.fromJson(v as Map<String, dynamic>),
    ),
    problems: $checkedConvert(
      'problems',
      (v) => (v as List<dynamic>)
          .map((e) => StoredCopy.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
    recoveries: $checkedConvert(
      'recoveries',
      (v) => (v as List<dynamic>)
          .map((e) => Recovery.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$ResilienceDashboardToJson(
  ResilienceDashboard instance,
) => <String, dynamic>{
  'grid': instance.grid.map((e) => e.toJson()).toList(),
  'lastAvailabilityScan': instance.lastAvailabilityScan?.toJson(),
  'lastIntegrityScan': instance.lastIntegrityScan?.toJson(),
  'intervals': instance.intervals.toJson(),
  'problems': instance.problems.map((e) => e.toJson()).toList(),
  'recoveries': instance.recoveries.map((e) => e.toJson()).toList(),
};
