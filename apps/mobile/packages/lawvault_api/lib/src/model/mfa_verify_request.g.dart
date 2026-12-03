// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mfa_verify_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MfaVerifyRequestCWProxy {
  MfaVerifyRequest mfaToken(String mfaToken);

  MfaVerifyRequest code(String code);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MfaVerifyRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MfaVerifyRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  MfaVerifyRequest call({String mfaToken, String code});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfMfaVerifyRequest.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfMfaVerifyRequest.copyWith.fieldName(...)`
class _$MfaVerifyRequestCWProxyImpl implements _$MfaVerifyRequestCWProxy {
  const _$MfaVerifyRequestCWProxyImpl(this._value);

  final MfaVerifyRequest _value;

  @override
  MfaVerifyRequest mfaToken(String mfaToken) => this(mfaToken: mfaToken);

  @override
  MfaVerifyRequest code(String code) => this(code: code);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MfaVerifyRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MfaVerifyRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  MfaVerifyRequest call({
    Object? mfaToken = const $CopyWithPlaceholder(),
    Object? code = const $CopyWithPlaceholder(),
  }) {
    return MfaVerifyRequest(
      mfaToken: mfaToken == const $CopyWithPlaceholder()
          ? _value.mfaToken
          // ignore: cast_nullable_to_non_nullable
          : mfaToken as String,
      code: code == const $CopyWithPlaceholder()
          ? _value.code
          // ignore: cast_nullable_to_non_nullable
          : code as String,
    );
  }
}

extension $MfaVerifyRequestCopyWith on MfaVerifyRequest {
  /// Returns a callable class that can be used as follows: `instanceOfMfaVerifyRequest.copyWith(...)` or like so:`instanceOfMfaVerifyRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MfaVerifyRequestCWProxy get copyWith => _$MfaVerifyRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MfaVerifyRequest _$MfaVerifyRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('MfaVerifyRequest', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['mfaToken', 'code']);
      final val = MfaVerifyRequest(
        mfaToken: $checkedConvert('mfaToken', (v) => v as String),
        code: $checkedConvert('code', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$MfaVerifyRequestToJson(MfaVerifyRequest instance) =>
    <String, dynamic>{'mfaToken': instance.mfaToken, 'code': instance.code};
