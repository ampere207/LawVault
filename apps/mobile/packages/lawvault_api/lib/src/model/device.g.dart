// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'device.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$DeviceCWProxy {
  Device id(String id);

  Device userId(String userId);

  Device userName(String userName);

  Device platform(DevicePlatformEnum platform);

  Device model(String model);

  Device securityLevel(KeySecurityLevel securityLevel);

  Device status(DeviceStatus status);

  Device attestationNote(String attestationNote);

  Device attestationState(DeviceAttestationStateEnum? attestationState);

  Device registeredTxId(String? registeredTxId);

  Device revokedAt(DateTime? revokedAt);

  Device revokedReason(String? revokedReason);

  Device createdAt(DateTime createdAt);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Device(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Device(...).copyWith(id: 12, name: "My name")
  /// ````
  Device call({
    String id,
    String userId,
    String userName,
    DevicePlatformEnum platform,
    String model,
    KeySecurityLevel securityLevel,
    DeviceStatus status,
    String attestationNote,
    DeviceAttestationStateEnum? attestationState,
    String? registeredTxId,
    DateTime? revokedAt,
    String? revokedReason,
    DateTime createdAt,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfDevice.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfDevice.copyWith.fieldName(...)`
class _$DeviceCWProxyImpl implements _$DeviceCWProxy {
  const _$DeviceCWProxyImpl(this._value);

  final Device _value;

  @override
  Device id(String id) => this(id: id);

  @override
  Device userId(String userId) => this(userId: userId);

  @override
  Device userName(String userName) => this(userName: userName);

  @override
  Device platform(DevicePlatformEnum platform) => this(platform: platform);

  @override
  Device model(String model) => this(model: model);

  @override
  Device securityLevel(KeySecurityLevel securityLevel) =>
      this(securityLevel: securityLevel);

  @override
  Device status(DeviceStatus status) => this(status: status);

  @override
  Device attestationNote(String attestationNote) =>
      this(attestationNote: attestationNote);

  @override
  Device attestationState(DeviceAttestationStateEnum? attestationState) =>
      this(attestationState: attestationState);

  @override
  Device registeredTxId(String? registeredTxId) =>
      this(registeredTxId: registeredTxId);

  @override
  Device revokedAt(DateTime? revokedAt) => this(revokedAt: revokedAt);

  @override
  Device revokedReason(String? revokedReason) =>
      this(revokedReason: revokedReason);

  @override
  Device createdAt(DateTime createdAt) => this(createdAt: createdAt);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Device(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Device(...).copyWith(id: 12, name: "My name")
  /// ````
  Device call({
    Object? id = const $CopyWithPlaceholder(),
    Object? userId = const $CopyWithPlaceholder(),
    Object? userName = const $CopyWithPlaceholder(),
    Object? platform = const $CopyWithPlaceholder(),
    Object? model = const $CopyWithPlaceholder(),
    Object? securityLevel = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? attestationNote = const $CopyWithPlaceholder(),
    Object? attestationState = const $CopyWithPlaceholder(),
    Object? registeredTxId = const $CopyWithPlaceholder(),
    Object? revokedAt = const $CopyWithPlaceholder(),
    Object? revokedReason = const $CopyWithPlaceholder(),
    Object? createdAt = const $CopyWithPlaceholder(),
  }) {
    return Device(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      userId: userId == const $CopyWithPlaceholder()
          ? _value.userId
          // ignore: cast_nullable_to_non_nullable
          : userId as String,
      userName: userName == const $CopyWithPlaceholder()
          ? _value.userName
          // ignore: cast_nullable_to_non_nullable
          : userName as String,
      platform: platform == const $CopyWithPlaceholder()
          ? _value.platform
          // ignore: cast_nullable_to_non_nullable
          : platform as DevicePlatformEnum,
      model: model == const $CopyWithPlaceholder()
          ? _value.model
          // ignore: cast_nullable_to_non_nullable
          : model as String,
      securityLevel: securityLevel == const $CopyWithPlaceholder()
          ? _value.securityLevel
          // ignore: cast_nullable_to_non_nullable
          : securityLevel as KeySecurityLevel,
      status: status == const $CopyWithPlaceholder()
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as DeviceStatus,
      attestationNote: attestationNote == const $CopyWithPlaceholder()
          ? _value.attestationNote
          // ignore: cast_nullable_to_non_nullable
          : attestationNote as String,
      attestationState: attestationState == const $CopyWithPlaceholder()
          ? _value.attestationState
          // ignore: cast_nullable_to_non_nullable
          : attestationState as DeviceAttestationStateEnum?,
      registeredTxId: registeredTxId == const $CopyWithPlaceholder()
          ? _value.registeredTxId
          // ignore: cast_nullable_to_non_nullable
          : registeredTxId as String?,
      revokedAt: revokedAt == const $CopyWithPlaceholder()
          ? _value.revokedAt
          // ignore: cast_nullable_to_non_nullable
          : revokedAt as DateTime?,
      revokedReason: revokedReason == const $CopyWithPlaceholder()
          ? _value.revokedReason
          // ignore: cast_nullable_to_non_nullable
          : revokedReason as String?,
      createdAt: createdAt == const $CopyWithPlaceholder()
          ? _value.createdAt
          // ignore: cast_nullable_to_non_nullable
          : createdAt as DateTime,
    );
  }
}

extension $DeviceCopyWith on Device {
  /// Returns a callable class that can be used as follows: `instanceOfDevice.copyWith(...)` or like so:`instanceOfDevice.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$DeviceCWProxy get copyWith => _$DeviceCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Device _$DeviceFromJson(Map<String, dynamic> json) =>
    $checkedCreate('Device', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'userId',
          'userName',
          'platform',
          'model',
          'securityLevel',
          'status',
          'attestationNote',
          'attestationState',
          'registeredTxId',
          'revokedAt',
          'revokedReason',
          'createdAt',
        ],
      );
      final val = Device(
        id: $checkedConvert('id', (v) => v as String),
        userId: $checkedConvert('userId', (v) => v as String),
        userName: $checkedConvert('userName', (v) => v as String),
        platform: $checkedConvert(
          'platform',
          (v) => $enumDecode(_$DevicePlatformEnumEnumMap, v),
        ),
        model: $checkedConvert('model', (v) => v as String),
        securityLevel: $checkedConvert(
          'securityLevel',
          (v) => $enumDecode(_$KeySecurityLevelEnumMap, v),
        ),
        status: $checkedConvert(
          'status',
          (v) => $enumDecode(_$DeviceStatusEnumMap, v),
        ),
        attestationNote: $checkedConvert('attestationNote', (v) => v as String),
        attestationState: $checkedConvert(
          'attestationState',
          (v) => $enumDecodeNullable(_$DeviceAttestationStateEnumEnumMap, v),
        ),
        registeredTxId: $checkedConvert('registeredTxId', (v) => v as String?),
        revokedAt: $checkedConvert(
          'revokedAt',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
        revokedReason: $checkedConvert('revokedReason', (v) => v as String?),
        createdAt: $checkedConvert(
          'createdAt',
          (v) => DateTime.parse(v as String),
        ),
      );
      return val;
    });

Map<String, dynamic> _$DeviceToJson(Device instance) => <String, dynamic>{
  'id': instance.id,
  'userId': instance.userId,
  'userName': instance.userName,
  'platform': _$DevicePlatformEnumEnumMap[instance.platform]!,
  'model': instance.model,
  'securityLevel': _$KeySecurityLevelEnumMap[instance.securityLevel]!,
  'status': _$DeviceStatusEnumMap[instance.status]!,
  'attestationNote': instance.attestationNote,
  'attestationState':
      _$DeviceAttestationStateEnumEnumMap[instance.attestationState],
  'registeredTxId': instance.registeredTxId,
  'revokedAt': instance.revokedAt?.toIso8601String(),
  'revokedReason': instance.revokedReason,
  'createdAt': instance.createdAt.toIso8601String(),
};

const _$DevicePlatformEnumEnumMap = {
  DevicePlatformEnum.ANDROID: 'ANDROID',
  DevicePlatformEnum.IOS: 'IOS',
  DevicePlatformEnum.DEV: 'DEV',
};

const _$KeySecurityLevelEnumMap = {
  KeySecurityLevel.STRONGBOX: 'STRONGBOX',
  KeySecurityLevel.TEE: 'TEE',
  KeySecurityLevel.SECURE_ENCLAVE: 'SECURE_ENCLAVE',
  KeySecurityLevel.SOFTWARE: 'SOFTWARE',
};

const _$DeviceStatusEnumMap = {
  DeviceStatus.PENDING_LEDGER: 'PENDING_LEDGER',
  DeviceStatus.ACTIVE: 'ACTIVE',
  DeviceStatus.REVOKED: 'REVOKED',
};

const _$DeviceAttestationStateEnumEnumMap = {
  DeviceAttestationStateEnum.ROOT_VERIFIED: 'ROOT_VERIFIED',
  DeviceAttestationStateEnum.UNKNOWN_ROOT: 'UNKNOWN_ROOT',
  DeviceAttestationStateEnum.NO_CHAIN: 'NO_CHAIN',
};
