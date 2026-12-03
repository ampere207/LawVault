// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mfa_enroll_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MfaEnrollResponseCWProxy {
  MfaEnrollResponse otpauthUri(String otpauthUri);

  MfaEnrollResponse secret(String secret);

  MfaEnrollResponse issuer(String issuer);

  MfaEnrollResponse account(String account);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MfaEnrollResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MfaEnrollResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  MfaEnrollResponse call({
    String otpauthUri,
    String secret,
    String issuer,
    String account,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfMfaEnrollResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfMfaEnrollResponse.copyWith.fieldName(...)`
class _$MfaEnrollResponseCWProxyImpl implements _$MfaEnrollResponseCWProxy {
  const _$MfaEnrollResponseCWProxyImpl(this._value);

  final MfaEnrollResponse _value;

  @override
  MfaEnrollResponse otpauthUri(String otpauthUri) =>
      this(otpauthUri: otpauthUri);

  @override
  MfaEnrollResponse secret(String secret) => this(secret: secret);

  @override
  MfaEnrollResponse issuer(String issuer) => this(issuer: issuer);

  @override
  MfaEnrollResponse account(String account) => this(account: account);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MfaEnrollResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MfaEnrollResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  MfaEnrollResponse call({
    Object? otpauthUri = const $CopyWithPlaceholder(),
    Object? secret = const $CopyWithPlaceholder(),
    Object? issuer = const $CopyWithPlaceholder(),
    Object? account = const $CopyWithPlaceholder(),
  }) {
    return MfaEnrollResponse(
      otpauthUri: otpauthUri == const $CopyWithPlaceholder()
          ? _value.otpauthUri
          // ignore: cast_nullable_to_non_nullable
          : otpauthUri as String,
      secret: secret == const $CopyWithPlaceholder()
          ? _value.secret
          // ignore: cast_nullable_to_non_nullable
          : secret as String,
      issuer: issuer == const $CopyWithPlaceholder()
          ? _value.issuer
          // ignore: cast_nullable_to_non_nullable
          : issuer as String,
      account: account == const $CopyWithPlaceholder()
          ? _value.account
          // ignore: cast_nullable_to_non_nullable
          : account as String,
    );
  }
}

extension $MfaEnrollResponseCopyWith on MfaEnrollResponse {
  /// Returns a callable class that can be used as follows: `instanceOfMfaEnrollResponse.copyWith(...)` or like so:`instanceOfMfaEnrollResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MfaEnrollResponseCWProxy get copyWith =>
      _$MfaEnrollResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MfaEnrollResponse _$MfaEnrollResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('MfaEnrollResponse', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['otpauthUri', 'secret', 'issuer', 'account'],
      );
      final val = MfaEnrollResponse(
        otpauthUri: $checkedConvert('otpauthUri', (v) => v as String),
        secret: $checkedConvert('secret', (v) => v as String),
        issuer: $checkedConvert('issuer', (v) => v as String),
        account: $checkedConvert('account', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$MfaEnrollResponseToJson(MfaEnrollResponse instance) =>
    <String, dynamic>{
      'otpauthUri': instance.otpauthUri,
      'secret': instance.secret,
      'issuer': instance.issuer,
      'account': instance.account,
    };
