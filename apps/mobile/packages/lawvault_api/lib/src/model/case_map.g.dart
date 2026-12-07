// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'case_map.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CaseMapCWProxy {
  CaseMap points(List<MapPoint> points);

  CaseMap noLocation(List<CaseMapNoLocationInner> noLocation);

  CaseMap tasks(List<Task> tasks);

  CaseMap conflicts(List<MapConflict> conflicts);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CaseMap(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CaseMap(...).copyWith(id: 12, name: "My name")
  /// ````
  CaseMap call({
    List<MapPoint> points,
    List<CaseMapNoLocationInner> noLocation,
    List<Task> tasks,
    List<MapConflict> conflicts,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCaseMap.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCaseMap.copyWith.fieldName(...)`
class _$CaseMapCWProxyImpl implements _$CaseMapCWProxy {
  const _$CaseMapCWProxyImpl(this._value);

  final CaseMap _value;

  @override
  CaseMap points(List<MapPoint> points) => this(points: points);

  @override
  CaseMap noLocation(List<CaseMapNoLocationInner> noLocation) =>
      this(noLocation: noLocation);

  @override
  CaseMap tasks(List<Task> tasks) => this(tasks: tasks);

  @override
  CaseMap conflicts(List<MapConflict> conflicts) => this(conflicts: conflicts);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CaseMap(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CaseMap(...).copyWith(id: 12, name: "My name")
  /// ````
  CaseMap call({
    Object? points = const $CopyWithPlaceholder(),
    Object? noLocation = const $CopyWithPlaceholder(),
    Object? tasks = const $CopyWithPlaceholder(),
    Object? conflicts = const $CopyWithPlaceholder(),
  }) {
    return CaseMap(
      points: points == const $CopyWithPlaceholder()
          ? _value.points
          // ignore: cast_nullable_to_non_nullable
          : points as List<MapPoint>,
      noLocation: noLocation == const $CopyWithPlaceholder()
          ? _value.noLocation
          // ignore: cast_nullable_to_non_nullable
          : noLocation as List<CaseMapNoLocationInner>,
      tasks: tasks == const $CopyWithPlaceholder()
          ? _value.tasks
          // ignore: cast_nullable_to_non_nullable
          : tasks as List<Task>,
      conflicts: conflicts == const $CopyWithPlaceholder()
          ? _value.conflicts
          // ignore: cast_nullable_to_non_nullable
          : conflicts as List<MapConflict>,
    );
  }
}

extension $CaseMapCopyWith on CaseMap {
  /// Returns a callable class that can be used as follows: `instanceOfCaseMap.copyWith(...)` or like so:`instanceOfCaseMap.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CaseMapCWProxy get copyWith => _$CaseMapCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CaseMap _$CaseMapFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CaseMap', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['points', 'noLocation', 'tasks', 'conflicts'],
      );
      final val = CaseMap(
        points: $checkedConvert(
          'points',
          (v) => (v as List<dynamic>)
              .map((e) => MapPoint.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        noLocation: $checkedConvert(
          'noLocation',
          (v) => (v as List<dynamic>)
              .map(
                (e) =>
                    CaseMapNoLocationInner.fromJson(e as Map<String, dynamic>),
              )
              .toList(),
        ),
        tasks: $checkedConvert(
          'tasks',
          (v) => (v as List<dynamic>)
              .map((e) => Task.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        conflicts: $checkedConvert(
          'conflicts',
          (v) => (v as List<dynamic>)
              .map((e) => MapConflict.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$CaseMapToJson(CaseMap instance) => <String, dynamic>{
  'points': instance.points.map((e) => e.toJson()).toList(),
  'noLocation': instance.noLocation.map((e) => e.toJson()).toList(),
  'tasks': instance.tasks.map((e) => e.toJson()).toList(),
  'conflicts': instance.conflicts.map((e) => e.toJson()).toList(),
};
