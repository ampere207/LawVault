// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'enrollable_users_items_inner.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$EnrollableUsersItemsInnerCWProxy {
  EnrollableUsersItemsInner id(String id);

  EnrollableUsersItemsInner name(String name);

  EnrollableUsersItemsInner username(String username);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `EnrollableUsersItemsInner(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// EnrollableUsersItemsInner(...).copyWith(id: 12, name: "My name")
  /// ````
  EnrollableUsersItemsInner call({String id, String name, String username});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfEnrollableUsersItemsInner.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfEnrollableUsersItemsInner.copyWith.fieldName(...)`
class _$EnrollableUsersItemsInnerCWProxyImpl
    implements _$EnrollableUsersItemsInnerCWProxy {
  const _$EnrollableUsersItemsInnerCWProxyImpl(this._value);

  final EnrollableUsersItemsInner _value;

  @override
  EnrollableUsersItemsInner id(String id) => this(id: id);

  @override
  EnrollableUsersItemsInner name(String name) => this(name: name);

  @override
  EnrollableUsersItemsInner username(String username) =>
      this(username: username);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `EnrollableUsersItemsInner(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// EnrollableUsersItemsInner(...).copyWith(id: 12, name: "My name")
  /// ````
  EnrollableUsersItemsInner call({
    Object? id = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? username = const $CopyWithPlaceholder(),
  }) {
    return EnrollableUsersItemsInner(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
      username: username == const $CopyWithPlaceholder()
          ? _value.username
          // ignore: cast_nullable_to_non_nullable
          : username as String,
    );
  }
}

extension $EnrollableUsersItemsInnerCopyWith on EnrollableUsersItemsInner {
  /// Returns a callable class that can be used as follows: `instanceOfEnrollableUsersItemsInner.copyWith(...)` or like so:`instanceOfEnrollableUsersItemsInner.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$EnrollableUsersItemsInnerCWProxy get copyWith =>
      _$EnrollableUsersItemsInnerCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EnrollableUsersItemsInner _$EnrollableUsersItemsInnerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('EnrollableUsersItemsInner', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['id', 'name', 'username']);
  final val = EnrollableUsersItemsInner(
    id: $checkedConvert('id', (v) => v as String),
    name: $checkedConvert('name', (v) => v as String),
    username: $checkedConvert('username', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$EnrollableUsersItemsInnerToJson(
  EnrollableUsersItemsInner instance,
) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'username': instance.username,
};
