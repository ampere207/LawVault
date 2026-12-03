// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_list.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$UserListCWProxy {
  UserList items(List<UserSummary> items);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `UserList(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// UserList(...).copyWith(id: 12, name: "My name")
  /// ````
  UserList call({List<UserSummary> items});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfUserList.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfUserList.copyWith.fieldName(...)`
class _$UserListCWProxyImpl implements _$UserListCWProxy {
  const _$UserListCWProxyImpl(this._value);

  final UserList _value;

  @override
  UserList items(List<UserSummary> items) => this(items: items);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `UserList(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// UserList(...).copyWith(id: 12, name: "My name")
  /// ````
  UserList call({Object? items = const $CopyWithPlaceholder()}) {
    return UserList(
      items: items == const $CopyWithPlaceholder()
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<UserSummary>,
    );
  }
}

extension $UserListCopyWith on UserList {
  /// Returns a callable class that can be used as follows: `instanceOfUserList.copyWith(...)` or like so:`instanceOfUserList.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$UserListCWProxy get copyWith => _$UserListCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserList _$UserListFromJson(Map<String, dynamic> json) =>
    $checkedCreate('UserList', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['items']);
      final val = UserList(
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map((e) => UserSummary.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$UserListToJson(UserList instance) => <String, dynamic>{
  'items': instance.items.map((e) => e.toJson()).toList(),
};
