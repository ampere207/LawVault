//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/device_status.dart';
import 'package:lawvault_api/src/model/key_security_level.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'device.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Device {
  /// Returns a new [Device] instance.
  Device({
    required this.id,

    required this.userId,

    required this.userName,

    required this.platform,

    required this.model,

    required this.securityLevel,

    required this.status,

    required this.attestationNote,

    required this.attestationState,

    required this.registeredTxId,

    required this.revokedAt,

    required this.revokedReason,

    required this.createdAt,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'userId', required: true, includeIfNull: false)
  final String userId;

  @JsonKey(name: r'userName', required: true, includeIfNull: false)
  final String userName;

  @JsonKey(name: r'platform', required: true, includeIfNull: false)
  final DevicePlatformEnum platform;

  @JsonKey(name: r'model', required: true, includeIfNull: false)
  final String model;

  @JsonKey(name: r'securityLevel', required: true, includeIfNull: false)
  final KeySecurityLevel securityLevel;

  @JsonKey(name: r'status', required: true, includeIfNull: false)
  final DeviceStatus status;

  /// What was checked about the key attestation, in plain words.
  @JsonKey(name: r'attestationNote', required: true, includeIfNull: false)
  final String attestationNote;

  /// ROOT_VERIFIED: the chain ends in a pinned Google attestation root. UNKNOWN_ROOT: consistent but not a Google root. NO_CHAIN: none sent. null: enrolled before the roots were pinned, not re-checked.
  @JsonKey(name: r'attestationState', required: true, includeIfNull: true)
  final DeviceAttestationStateEnum? attestationState;

  @JsonKey(name: r'registeredTxId', required: true, includeIfNull: true)
  final String? registeredTxId;

  @JsonKey(name: r'revokedAt', required: true, includeIfNull: true)
  final DateTime? revokedAt;

  @JsonKey(name: r'revokedReason', required: true, includeIfNull: true)
  final String? revokedReason;

  @JsonKey(name: r'createdAt', required: true, includeIfNull: false)
  final DateTime createdAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Device &&
          other.id == id &&
          other.userId == userId &&
          other.userName == userName &&
          other.platform == platform &&
          other.model == model &&
          other.securityLevel == securityLevel &&
          other.status == status &&
          other.attestationNote == attestationNote &&
          other.attestationState == attestationState &&
          other.registeredTxId == registeredTxId &&
          other.revokedAt == revokedAt &&
          other.revokedReason == revokedReason &&
          other.createdAt == createdAt;

  @override
  int get hashCode =>
      id.hashCode +
      userId.hashCode +
      userName.hashCode +
      platform.hashCode +
      model.hashCode +
      securityLevel.hashCode +
      status.hashCode +
      attestationNote.hashCode +
      (attestationState == null ? 0 : attestationState.hashCode) +
      (registeredTxId == null ? 0 : registeredTxId.hashCode) +
      (revokedAt == null ? 0 : revokedAt.hashCode) +
      (revokedReason == null ? 0 : revokedReason.hashCode) +
      createdAt.hashCode;

  factory Device.fromJson(Map<String, dynamic> json) => _$DeviceFromJson(json);

  Map<String, dynamic> toJson() => _$DeviceToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum DevicePlatformEnum {
  @JsonValue(r'ANDROID')
  ANDROID(r'ANDROID'),
  @JsonValue(r'IOS')
  IOS(r'IOS'),
  @JsonValue(r'DEV')
  DEV(r'DEV');

  const DevicePlatformEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

/// ROOT_VERIFIED: the chain ends in a pinned Google attestation root. UNKNOWN_ROOT: consistent but not a Google root. NO_CHAIN: none sent. null: enrolled before the roots were pinned, not re-checked.
enum DeviceAttestationStateEnum {
  @JsonValue(r'ROOT_VERIFIED')
  ROOT_VERIFIED(r'ROOT_VERIFIED'),
  @JsonValue(r'UNKNOWN_ROOT')
  UNKNOWN_ROOT(r'UNKNOWN_ROOT'),
  @JsonValue(r'NO_CHAIN')
  NO_CHAIN(r'NO_CHAIN');

  const DeviceAttestationStateEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
