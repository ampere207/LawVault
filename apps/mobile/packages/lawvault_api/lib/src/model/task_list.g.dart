// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'task_list.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$TaskListCWProxy {
  TaskList items(List<Task> items);

  TaskList canManage(bool canManage);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `TaskList(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// TaskList(...).copyWith(id: 12, name: "My name")
  /// ````
  TaskList call({List<Task> items, bool canManage});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfTaskList.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfTaskList.copyWith.fieldName(...)`
class _$TaskListCWProxyImpl implements _$TaskListCWProxy {
  const _$TaskListCWProxyImpl(this._value);

  final TaskList _value;

  @override
  TaskList items(List<Task> items) => this(items: items);

  @override
  TaskList canManage(bool canManage) => this(canManage: canManage);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `TaskList(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// TaskList(...).copyWith(id: 12, name: "My name")
  /// ````
  TaskList call({
    Object? items = const $CopyWithPlaceholder(),
    Object? canManage = const $CopyWithPlaceholder(),
  }) {
    return TaskList(
      items: items == const $CopyWithPlaceholder()
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<Task>,
      canManage: canManage == const $CopyWithPlaceholder()
          ? _value.canManage
          // ignore: cast_nullable_to_non_nullable
          : canManage as bool,
    );
  }
}

extension $TaskListCopyWith on TaskList {
  /// Returns a callable class that can be used as follows: `instanceOfTaskList.copyWith(...)` or like so:`instanceOfTaskList.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$TaskListCWProxy get copyWith => _$TaskListCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TaskList _$TaskListFromJson(Map<String, dynamic> json) =>
    $checkedCreate('TaskList', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['items', 'canManage']);
      final val = TaskList(
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map((e) => Task.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        canManage: $checkedConvert('canManage', (v) => v as bool),
      );
      return val;
    });

Map<String, dynamic> _$TaskListToJson(TaskList instance) => <String, dynamic>{
  'items': instance.items.map((e) => e.toJson()).toList(),
  'canManage': instance.canManage,
};
