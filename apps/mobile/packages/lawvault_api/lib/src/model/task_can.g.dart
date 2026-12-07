// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'task_can.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$TaskCanCWProxy {
  TaskCan manage(bool manage);

  TaskCan complete(bool complete);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `TaskCan(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// TaskCan(...).copyWith(id: 12, name: "My name")
  /// ````
  TaskCan call({bool manage, bool complete});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfTaskCan.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfTaskCan.copyWith.fieldName(...)`
class _$TaskCanCWProxyImpl implements _$TaskCanCWProxy {
  const _$TaskCanCWProxyImpl(this._value);

  final TaskCan _value;

  @override
  TaskCan manage(bool manage) => this(manage: manage);

  @override
  TaskCan complete(bool complete) => this(complete: complete);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `TaskCan(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// TaskCan(...).copyWith(id: 12, name: "My name")
  /// ````
  TaskCan call({
    Object? manage = const $CopyWithPlaceholder(),
    Object? complete = const $CopyWithPlaceholder(),
  }) {
    return TaskCan(
      manage: manage == const $CopyWithPlaceholder()
          ? _value.manage
          // ignore: cast_nullable_to_non_nullable
          : manage as bool,
      complete: complete == const $CopyWithPlaceholder()
          ? _value.complete
          // ignore: cast_nullable_to_non_nullable
          : complete as bool,
    );
  }
}

extension $TaskCanCopyWith on TaskCan {
  /// Returns a callable class that can be used as follows: `instanceOfTaskCan.copyWith(...)` or like so:`instanceOfTaskCan.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$TaskCanCWProxy get copyWith => _$TaskCanCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TaskCan _$TaskCanFromJson(Map<String, dynamic> json) =>
    $checkedCreate('TaskCan', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['manage', 'complete']);
      final val = TaskCan(
        manage: $checkedConvert('manage', (v) => v as bool),
        complete: $checkedConvert('complete', (v) => v as bool),
      );
      return val;
    });

Map<String, dynamic> _$TaskCanToJson(TaskCan instance) => <String, dynamic>{
  'manage': instance.manage,
  'complete': instance.complete,
};
