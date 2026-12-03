// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mfa_enroll_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MfaEnrollRequestCWProxy {
  MfaEnrollRequest mfaToken(String mfaToken);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MfaEnrollRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MfaEnrollRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  MfaEnrollRequest call({String mfaToken});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfMfaEnrollRequest.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfMfaEnrollRequest.copyWith.fieldName(...)`
class _$MfaEnrollRequestCWProxyImpl implements _$MfaEnrollRequestCWProxy {
  const _$MfaEnrollRequestCWProxyImpl(this._value);

  final MfaEnrollRequest _value;

  @override
  MfaEnrollRequest mfaToken(String mfaToken) => this(mfaToken: mfaToken);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MfaEnrollRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MfaEnrollRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  MfaEnrollRequest call({Object? mfaToken = const $CopyWithPlaceholder()}) {
    return MfaEnrollRequest(
      mfaToken: mfaToken == const $CopyWithPlaceholder()
          ? _value.mfaToken
          // ignore: cast_nullable_to_non_nullable
          : mfaToken as String,
    );
  }
}

extension $MfaEnrollRequestCopyWith on MfaEnrollRequest {
  /// Returns a callable class that can be used as follows: `instanceOfMfaEnrollRequest.copyWith(...)` or like so:`instanceOfMfaEnrollRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MfaEnrollRequestCWProxy get copyWith => _$MfaEnrollRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MfaEnrollRequest _$MfaEnrollRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('MfaEnrollRequest', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['mfaToken']);
      final val = MfaEnrollRequest(
        mfaToken: $checkedConvert('mfaToken', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$MfaEnrollRequestToJson(MfaEnrollRequest instance) =>
    <String, dynamic>{'mfaToken': instance.mfaToken};
