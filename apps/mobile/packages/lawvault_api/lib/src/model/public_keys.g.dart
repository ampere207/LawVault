// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'public_keys.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PublicKeysCWProxy {
  PublicKeys keys(List<PublicKeysKeysInner> keys);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PublicKeys(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PublicKeys(...).copyWith(id: 12, name: "My name")
  /// ````
  PublicKeys call({List<PublicKeysKeysInner> keys});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfPublicKeys.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfPublicKeys.copyWith.fieldName(...)`
class _$PublicKeysCWProxyImpl implements _$PublicKeysCWProxy {
  const _$PublicKeysCWProxyImpl(this._value);

  final PublicKeys _value;

  @override
  PublicKeys keys(List<PublicKeysKeysInner> keys) => this(keys: keys);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PublicKeys(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PublicKeys(...).copyWith(id: 12, name: "My name")
  /// ````
  PublicKeys call({Object? keys = const $CopyWithPlaceholder()}) {
    return PublicKeys(
      keys: keys == const $CopyWithPlaceholder()
          ? _value.keys
          // ignore: cast_nullable_to_non_nullable
          : keys as List<PublicKeysKeysInner>,
    );
  }
}

extension $PublicKeysCopyWith on PublicKeys {
  /// Returns a callable class that can be used as follows: `instanceOfPublicKeys.copyWith(...)` or like so:`instanceOfPublicKeys.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PublicKeysCWProxy get copyWith => _$PublicKeysCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PublicKeys _$PublicKeysFromJson(Map<String, dynamic> json) => $checkedCreate(
  'PublicKeys',
  json,
  ($checkedConvert) {
    $checkKeys(json, requiredKeys: const ['keys']);
    final val = PublicKeys(
      keys: $checkedConvert(
        'keys',
        (v) => (v as List<dynamic>)
            .map((e) => PublicKeysKeysInner.fromJson(e as Map<String, dynamic>))
            .toList(),
      ),
    );
    return val;
  },
);

Map<String, dynamic> _$PublicKeysToJson(PublicKeys instance) =>
    <String, dynamic>{'keys': instance.keys.map((e) => e.toJson()).toList()};
