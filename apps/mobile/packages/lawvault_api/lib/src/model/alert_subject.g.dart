// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'alert_subject.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AlertSubjectCWProxy {
  AlertSubject id(String id);

  AlertSubject name(String name);

  AlertSubject roles(List<String> roles);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AlertSubject(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AlertSubject(...).copyWith(id: 12, name: "My name")
  /// ````
  AlertSubject call({String id, String name, List<String> roles});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfAlertSubject.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfAlertSubject.copyWith.fieldName(...)`
class _$AlertSubjectCWProxyImpl implements _$AlertSubjectCWProxy {
  const _$AlertSubjectCWProxyImpl(this._value);

  final AlertSubject _value;

  @override
  AlertSubject id(String id) => this(id: id);

  @override
  AlertSubject name(String name) => this(name: name);

  @override
  AlertSubject roles(List<String> roles) => this(roles: roles);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AlertSubject(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AlertSubject(...).copyWith(id: 12, name: "My name")
  /// ````
  AlertSubject call({
    Object? id = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? roles = const $CopyWithPlaceholder(),
  }) {
    return AlertSubject(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
      roles: roles == const $CopyWithPlaceholder()
          ? _value.roles
          // ignore: cast_nullable_to_non_nullable
          : roles as List<String>,
    );
  }
}

extension $AlertSubjectCopyWith on AlertSubject {
  /// Returns a callable class that can be used as follows: `instanceOfAlertSubject.copyWith(...)` or like so:`instanceOfAlertSubject.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AlertSubjectCWProxy get copyWith => _$AlertSubjectCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AlertSubject _$AlertSubjectFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AlertSubject', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['id', 'name', 'roles']);
      final val = AlertSubject(
        id: $checkedConvert('id', (v) => v as String),
        name: $checkedConvert('name', (v) => v as String),
        roles: $checkedConvert(
          'roles',
          (v) => (v as List<dynamic>).map((e) => e as String).toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$AlertSubjectToJson(AlertSubject instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'roles': instance.roles,
    };
