// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'person_ref.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PersonRefCWProxy {
  PersonRef id(String id);

  PersonRef name(String name);

  PersonRef username(String username);

  PersonRef org(OrgCode org);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PersonRef(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PersonRef(...).copyWith(id: 12, name: "My name")
  /// ````
  PersonRef call({String id, String name, String username, OrgCode org});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfPersonRef.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfPersonRef.copyWith.fieldName(...)`
class _$PersonRefCWProxyImpl implements _$PersonRefCWProxy {
  const _$PersonRefCWProxyImpl(this._value);

  final PersonRef _value;

  @override
  PersonRef id(String id) => this(id: id);

  @override
  PersonRef name(String name) => this(name: name);

  @override
  PersonRef username(String username) => this(username: username);

  @override
  PersonRef org(OrgCode org) => this(org: org);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PersonRef(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PersonRef(...).copyWith(id: 12, name: "My name")
  /// ````
  PersonRef call({
    Object? id = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? username = const $CopyWithPlaceholder(),
    Object? org = const $CopyWithPlaceholder(),
  }) {
    return PersonRef(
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
      org: org == const $CopyWithPlaceholder()
          ? _value.org
          // ignore: cast_nullable_to_non_nullable
          : org as OrgCode,
    );
  }
}

extension $PersonRefCopyWith on PersonRef {
  /// Returns a callable class that can be used as follows: `instanceOfPersonRef.copyWith(...)` or like so:`instanceOfPersonRef.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PersonRefCWProxy get copyWith => _$PersonRefCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PersonRef _$PersonRefFromJson(Map<String, dynamic> json) =>
    $checkedCreate('PersonRef', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['id', 'name', 'username', 'org']);
      final val = PersonRef(
        id: $checkedConvert('id', (v) => v as String),
        name: $checkedConvert('name', (v) => v as String),
        username: $checkedConvert('username', (v) => v as String),
        org: $checkedConvert('org', (v) => $enumDecode(_$OrgCodeEnumMap, v)),
      );
      return val;
    });

Map<String, dynamic> _$PersonRefToJson(PersonRef instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'username': instance.username,
  'org': _$OrgCodeEnumMap[instance.org]!,
};

const _$OrgCodeEnumMap = {
  OrgCode.POLICE: 'POLICE',
  OrgCode.FSL: 'FSL',
  OrgCode.COURT: 'COURT',
};
