// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'register_device_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RegisterDeviceRequestCWProxy {
  RegisterDeviceRequest enrollCode(String enrollCode);

  RegisterDeviceRequest platform(RegisterDeviceRequestPlatformEnum platform);

  RegisterDeviceRequest model(String model);

  RegisterDeviceRequest publicKeyPem(String publicKeyPem);

  RegisterDeviceRequest attestationChain(List<String> attestationChain);

  RegisterDeviceRequest securityLevel(KeySecurityLevel securityLevel);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RegisterDeviceRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RegisterDeviceRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  RegisterDeviceRequest call({
    String enrollCode,
    RegisterDeviceRequestPlatformEnum platform,
    String model,
    String publicKeyPem,
    List<String> attestationChain,
    KeySecurityLevel securityLevel,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRegisterDeviceRequest.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRegisterDeviceRequest.copyWith.fieldName(...)`
class _$RegisterDeviceRequestCWProxyImpl
    implements _$RegisterDeviceRequestCWProxy {
  const _$RegisterDeviceRequestCWProxyImpl(this._value);

  final RegisterDeviceRequest _value;

  @override
  RegisterDeviceRequest enrollCode(String enrollCode) =>
      this(enrollCode: enrollCode);

  @override
  RegisterDeviceRequest platform(RegisterDeviceRequestPlatformEnum platform) =>
      this(platform: platform);

  @override
  RegisterDeviceRequest model(String model) => this(model: model);

  @override
  RegisterDeviceRequest publicKeyPem(String publicKeyPem) =>
      this(publicKeyPem: publicKeyPem);

  @override
  RegisterDeviceRequest attestationChain(List<String> attestationChain) =>
      this(attestationChain: attestationChain);

  @override
  RegisterDeviceRequest securityLevel(KeySecurityLevel securityLevel) =>
      this(securityLevel: securityLevel);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RegisterDeviceRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RegisterDeviceRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  RegisterDeviceRequest call({
    Object? enrollCode = const $CopyWithPlaceholder(),
    Object? platform = const $CopyWithPlaceholder(),
    Object? model = const $CopyWithPlaceholder(),
    Object? publicKeyPem = const $CopyWithPlaceholder(),
    Object? attestationChain = const $CopyWithPlaceholder(),
    Object? securityLevel = const $CopyWithPlaceholder(),
  }) {
    return RegisterDeviceRequest(
      enrollCode: enrollCode == const $CopyWithPlaceholder()
          ? _value.enrollCode
          // ignore: cast_nullable_to_non_nullable
          : enrollCode as String,
      platform: platform == const $CopyWithPlaceholder()
          ? _value.platform
          // ignore: cast_nullable_to_non_nullable
          : platform as RegisterDeviceRequestPlatformEnum,
      model: model == const $CopyWithPlaceholder()
          ? _value.model
          // ignore: cast_nullable_to_non_nullable
          : model as String,
      publicKeyPem: publicKeyPem == const $CopyWithPlaceholder()
          ? _value.publicKeyPem
          // ignore: cast_nullable_to_non_nullable
          : publicKeyPem as String,
      attestationChain: attestationChain == const $CopyWithPlaceholder()
          ? _value.attestationChain
          // ignore: cast_nullable_to_non_nullable
          : attestationChain as List<String>,
      securityLevel: securityLevel == const $CopyWithPlaceholder()
          ? _value.securityLevel
          // ignore: cast_nullable_to_non_nullable
          : securityLevel as KeySecurityLevel,
    );
  }
}

extension $RegisterDeviceRequestCopyWith on RegisterDeviceRequest {
  /// Returns a callable class that can be used as follows: `instanceOfRegisterDeviceRequest.copyWith(...)` or like so:`instanceOfRegisterDeviceRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RegisterDeviceRequestCWProxy get copyWith =>
      _$RegisterDeviceRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RegisterDeviceRequest _$RegisterDeviceRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('RegisterDeviceRequest', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'enrollCode',
      'platform',
      'model',
      'publicKeyPem',
      'attestationChain',
      'securityLevel',
    ],
  );
  final val = RegisterDeviceRequest(
    enrollCode: $checkedConvert('enrollCode', (v) => v as String),
    platform: $checkedConvert(
      'platform',
      (v) => $enumDecode(_$RegisterDeviceRequestPlatformEnumEnumMap, v),
    ),
    model: $checkedConvert('model', (v) => v as String),
    publicKeyPem: $checkedConvert('publicKeyPem', (v) => v as String),
    attestationChain: $checkedConvert(
      'attestationChain',
      (v) => (v as List<dynamic>).map((e) => e as String).toList(),
    ),
    securityLevel: $checkedConvert(
      'securityLevel',
      (v) => $enumDecode(_$KeySecurityLevelEnumMap, v),
    ),
  );
  return val;
});

Map<String, dynamic> _$RegisterDeviceRequestToJson(
  RegisterDeviceRequest instance,
) => <String, dynamic>{
  'enrollCode': instance.enrollCode,
  'platform': _$RegisterDeviceRequestPlatformEnumEnumMap[instance.platform]!,
  'model': instance.model,
  'publicKeyPem': instance.publicKeyPem,
  'attestationChain': instance.attestationChain,
  'securityLevel': _$KeySecurityLevelEnumMap[instance.securityLevel]!,
};

const _$RegisterDeviceRequestPlatformEnumEnumMap = {
  RegisterDeviceRequestPlatformEnum.ANDROID: 'ANDROID',
  RegisterDeviceRequestPlatformEnum.IOS: 'IOS',
  RegisterDeviceRequestPlatformEnum.DEV: 'DEV',
};

const _$KeySecurityLevelEnumMap = {
  KeySecurityLevel.STRONGBOX: 'STRONGBOX',
  KeySecurityLevel.TEE: 'TEE',
  KeySecurityLevel.SECURE_ENCLAVE: 'SECURE_ENCLAVE',
  KeySecurityLevel.SOFTWARE: 'SOFTWARE',
};
