// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'login_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$LoginResponseCWProxy {
  LoginResponse stage(LoginResponseStageEnum stage);

  LoginResponse mfaToken(String mfaToken);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `LoginResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// LoginResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  LoginResponse call({LoginResponseStageEnum stage, String mfaToken});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfLoginResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfLoginResponse.copyWith.fieldName(...)`
class _$LoginResponseCWProxyImpl implements _$LoginResponseCWProxy {
  const _$LoginResponseCWProxyImpl(this._value);

  final LoginResponse _value;

  @override
  LoginResponse stage(LoginResponseStageEnum stage) => this(stage: stage);

  @override
  LoginResponse mfaToken(String mfaToken) => this(mfaToken: mfaToken);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `LoginResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// LoginResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  LoginResponse call({
    Object? stage = const $CopyWithPlaceholder(),
    Object? mfaToken = const $CopyWithPlaceholder(),
  }) {
    return LoginResponse(
      stage: stage == const $CopyWithPlaceholder()
          ? _value.stage
          // ignore: cast_nullable_to_non_nullable
          : stage as LoginResponseStageEnum,
      mfaToken: mfaToken == const $CopyWithPlaceholder()
          ? _value.mfaToken
          // ignore: cast_nullable_to_non_nullable
          : mfaToken as String,
    );
  }
}

extension $LoginResponseCopyWith on LoginResponse {
  /// Returns a callable class that can be used as follows: `instanceOfLoginResponse.copyWith(...)` or like so:`instanceOfLoginResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$LoginResponseCWProxy get copyWith => _$LoginResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LoginResponse _$LoginResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('LoginResponse', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['stage', 'mfaToken']);
      final val = LoginResponse(
        stage: $checkedConvert(
          'stage',
          (v) => $enumDecode(_$LoginResponseStageEnumEnumMap, v),
        ),
        mfaToken: $checkedConvert('mfaToken', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$LoginResponseToJson(LoginResponse instance) =>
    <String, dynamic>{
      'stage': _$LoginResponseStageEnumEnumMap[instance.stage]!,
      'mfaToken': instance.mfaToken,
    };

const _$LoginResponseStageEnumEnumMap = {
  LoginResponseStageEnum.MFA_VERIFY: 'MFA_VERIFY',
  LoginResponseStageEnum.MFA_ENROLL: 'MFA_ENROLL',
};
