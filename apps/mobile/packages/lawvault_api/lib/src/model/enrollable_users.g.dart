// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'enrollable_users.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$EnrollableUsersCWProxy {
  EnrollableUsers items(List<EnrollableUsersItemsInner> items);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `EnrollableUsers(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// EnrollableUsers(...).copyWith(id: 12, name: "My name")
  /// ````
  EnrollableUsers call({List<EnrollableUsersItemsInner> items});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfEnrollableUsers.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfEnrollableUsers.copyWith.fieldName(...)`
class _$EnrollableUsersCWProxyImpl implements _$EnrollableUsersCWProxy {
  const _$EnrollableUsersCWProxyImpl(this._value);

  final EnrollableUsers _value;

  @override
  EnrollableUsers items(List<EnrollableUsersItemsInner> items) =>
      this(items: items);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `EnrollableUsers(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// EnrollableUsers(...).copyWith(id: 12, name: "My name")
  /// ````
  EnrollableUsers call({Object? items = const $CopyWithPlaceholder()}) {
    return EnrollableUsers(
      items: items == const $CopyWithPlaceholder()
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<EnrollableUsersItemsInner>,
    );
  }
}

extension $EnrollableUsersCopyWith on EnrollableUsers {
  /// Returns a callable class that can be used as follows: `instanceOfEnrollableUsers.copyWith(...)` or like so:`instanceOfEnrollableUsers.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$EnrollableUsersCWProxy get copyWith => _$EnrollableUsersCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EnrollableUsers _$EnrollableUsersFromJson(Map<String, dynamic> json) =>
    $checkedCreate('EnrollableUsers', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['items']);
      final val = EnrollableUsers(
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map(
                (e) => EnrollableUsersItemsInner.fromJson(
                  e as Map<String, dynamic>,
                ),
              )
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$EnrollableUsersToJson(EnrollableUsers instance) =>
    <String, dynamic>{'items': instance.items.map((e) => e.toJson()).toList()};
