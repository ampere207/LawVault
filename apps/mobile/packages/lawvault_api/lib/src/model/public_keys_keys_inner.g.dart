// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'public_keys_keys_inner.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PublicKeysKeysInnerCWProxy {
  PublicKeysKeysInner kid(String kid);

  PublicKeysKeysInner alg(PublicKeysKeysInnerAlgEnum alg);

  PublicKeysKeysInner publicKey(String publicKey);

  PublicKeysKeysInner use(PublicKeysKeysInnerUseEnum use);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PublicKeysKeysInner(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PublicKeysKeysInner(...).copyWith(id: 12, name: "My name")
  /// ````
  PublicKeysKeysInner call({
    String kid,
    PublicKeysKeysInnerAlgEnum alg,
    String publicKey,
    PublicKeysKeysInnerUseEnum use,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfPublicKeysKeysInner.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfPublicKeysKeysInner.copyWith.fieldName(...)`
class _$PublicKeysKeysInnerCWProxyImpl implements _$PublicKeysKeysInnerCWProxy {
  const _$PublicKeysKeysInnerCWProxyImpl(this._value);

  final PublicKeysKeysInner _value;

  @override
  PublicKeysKeysInner kid(String kid) => this(kid: kid);

  @override
  PublicKeysKeysInner alg(PublicKeysKeysInnerAlgEnum alg) => this(alg: alg);

  @override
  PublicKeysKeysInner publicKey(String publicKey) => this(publicKey: publicKey);

  @override
  PublicKeysKeysInner use(PublicKeysKeysInnerUseEnum use) => this(use: use);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PublicKeysKeysInner(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PublicKeysKeysInner(...).copyWith(id: 12, name: "My name")
  /// ````
  PublicKeysKeysInner call({
    Object? kid = const $CopyWithPlaceholder(),
    Object? alg = const $CopyWithPlaceholder(),
    Object? publicKey = const $CopyWithPlaceholder(),
    Object? use = const $CopyWithPlaceholder(),
  }) {
    return PublicKeysKeysInner(
      kid: kid == const $CopyWithPlaceholder()
          ? _value.kid
          // ignore: cast_nullable_to_non_nullable
          : kid as String,
      alg: alg == const $CopyWithPlaceholder()
          ? _value.alg
          // ignore: cast_nullable_to_non_nullable
          : alg as PublicKeysKeysInnerAlgEnum,
      publicKey: publicKey == const $CopyWithPlaceholder()
          ? _value.publicKey
          // ignore: cast_nullable_to_non_nullable
          : publicKey as String,
      use: use == const $CopyWithPlaceholder()
          ? _value.use
          // ignore: cast_nullable_to_non_nullable
          : use as PublicKeysKeysInnerUseEnum,
    );
  }
}

extension $PublicKeysKeysInnerCopyWith on PublicKeysKeysInner {
  /// Returns a callable class that can be used as follows: `instanceOfPublicKeysKeysInner.copyWith(...)` or like so:`instanceOfPublicKeysKeysInner.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PublicKeysKeysInnerCWProxy get copyWith =>
      _$PublicKeysKeysInnerCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PublicKeysKeysInner _$PublicKeysKeysInnerFromJson(Map<String, dynamic> json) =>
    $checkedCreate('PublicKeysKeysInner', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['kid', 'alg', 'publicKey', 'use']);
      final val = PublicKeysKeysInner(
        kid: $checkedConvert('kid', (v) => v as String),
        alg: $checkedConvert(
          'alg',
          (v) => $enumDecode(_$PublicKeysKeysInnerAlgEnumEnumMap, v),
        ),
        publicKey: $checkedConvert('publicKey', (v) => v as String),
        use: $checkedConvert(
          'use',
          (v) => $enumDecode(_$PublicKeysKeysInnerUseEnumEnumMap, v),
        ),
      );
      return val;
    });

Map<String, dynamic> _$PublicKeysKeysInnerToJson(
  PublicKeysKeysInner instance,
) => <String, dynamic>{
  'kid': instance.kid,
  'alg': _$PublicKeysKeysInnerAlgEnumEnumMap[instance.alg]!,
  'publicKey': instance.publicKey,
  'use': _$PublicKeysKeysInnerUseEnumEnumMap[instance.use]!,
};

const _$PublicKeysKeysInnerAlgEnumEnumMap = {
  PublicKeysKeysInnerAlgEnum.ed25519: 'Ed25519',
};

const _$PublicKeysKeysInnerUseEnumEnumMap = {
  PublicKeysKeysInnerUseEnum.qr: 'qr',
  PublicKeysKeysInnerUseEnum.dossier: 'dossier',
};
