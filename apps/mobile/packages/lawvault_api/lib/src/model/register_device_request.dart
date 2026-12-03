//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/key_security_level.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'register_device_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RegisterDeviceRequest {
  /// Returns a new [RegisterDeviceRequest] instance.
  RegisterDeviceRequest({
    required this.enrollCode,

    required this.platform,

    required this.model,

    required this.publicKeyPem,

    required this.attestationChain,

    required this.securityLevel,
  });

  @JsonKey(name: r'enrollCode', required: true, includeIfNull: false)
  final String enrollCode;

  @JsonKey(name: r'platform', required: true, includeIfNull: false)
  final RegisterDeviceRequestPlatformEnum platform;

  @JsonKey(name: r'model', required: true, includeIfNull: false)
  final String model;

  @JsonKey(name: r'publicKeyPem', required: true, includeIfNull: false)
  final String publicKeyPem;

  @JsonKey(name: r'attestationChain', required: true, includeIfNull: false)
  final List<String> attestationChain;

  @JsonKey(name: r'securityLevel', required: true, includeIfNull: false)
  final KeySecurityLevel securityLevel;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RegisterDeviceRequest &&
          other.enrollCode == enrollCode &&
          other.platform == platform &&
          other.model == model &&
          other.publicKeyPem == publicKeyPem &&
          other.attestationChain == attestationChain &&
          other.securityLevel == securityLevel;

  @override
  int get hashCode =>
      enrollCode.hashCode +
      platform.hashCode +
      model.hashCode +
      publicKeyPem.hashCode +
      attestationChain.hashCode +
      securityLevel.hashCode;

  factory RegisterDeviceRequest.fromJson(Map<String, dynamic> json) =>
      _$RegisterDeviceRequestFromJson(json);

  Map<String, dynamic> toJson() => _$RegisterDeviceRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum RegisterDeviceRequestPlatformEnum {
  @JsonValue(r'ANDROID')
  ANDROID(r'ANDROID'),
  @JsonValue(r'IOS')
  IOS(r'IOS'),
  @JsonValue(r'DEV')
  DEV(r'DEV');

  const RegisterDeviceRequestPlatformEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
