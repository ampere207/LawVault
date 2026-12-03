// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'initiate_transfer_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$InitiateTransferRequestCWProxy {
  InitiateTransferRequest toOrg(OrgCode toOrg);

  InitiateTransferRequest toUserId(String? toUserId);

  InitiateTransferRequest reason(String reason);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `InitiateTransferRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// InitiateTransferRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  InitiateTransferRequest call({
    OrgCode toOrg,
    String? toUserId,
    String reason,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfInitiateTransferRequest.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfInitiateTransferRequest.copyWith.fieldName(...)`
class _$InitiateTransferRequestCWProxyImpl
    implements _$InitiateTransferRequestCWProxy {
  const _$InitiateTransferRequestCWProxyImpl(this._value);

  final InitiateTransferRequest _value;

  @override
  InitiateTransferRequest toOrg(OrgCode toOrg) => this(toOrg: toOrg);

  @override
  InitiateTransferRequest toUserId(String? toUserId) =>
      this(toUserId: toUserId);

  @override
  InitiateTransferRequest reason(String reason) => this(reason: reason);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `InitiateTransferRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// InitiateTransferRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  InitiateTransferRequest call({
    Object? toOrg = const $CopyWithPlaceholder(),
    Object? toUserId = const $CopyWithPlaceholder(),
    Object? reason = const $CopyWithPlaceholder(),
  }) {
    return InitiateTransferRequest(
      toOrg: toOrg == const $CopyWithPlaceholder()
          ? _value.toOrg
          // ignore: cast_nullable_to_non_nullable
          : toOrg as OrgCode,
      toUserId: toUserId == const $CopyWithPlaceholder()
          ? _value.toUserId
          // ignore: cast_nullable_to_non_nullable
          : toUserId as String?,
      reason: reason == const $CopyWithPlaceholder()
          ? _value.reason
          // ignore: cast_nullable_to_non_nullable
          : reason as String,
    );
  }
}

extension $InitiateTransferRequestCopyWith on InitiateTransferRequest {
  /// Returns a callable class that can be used as follows: `instanceOfInitiateTransferRequest.copyWith(...)` or like so:`instanceOfInitiateTransferRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$InitiateTransferRequestCWProxy get copyWith =>
      _$InitiateTransferRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

InitiateTransferRequest _$InitiateTransferRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('InitiateTransferRequest', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['toOrg', 'reason']);
  final val = InitiateTransferRequest(
    toOrg: $checkedConvert('toOrg', (v) => $enumDecode(_$OrgCodeEnumMap, v)),
    toUserId: $checkedConvert('toUserId', (v) => v as String?),
    reason: $checkedConvert('reason', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$InitiateTransferRequestToJson(
  InitiateTransferRequest instance,
) => <String, dynamic>{
  'toOrg': _$OrgCodeEnumMap[instance.toOrg]!,
  'toUserId': ?instance.toUserId,
  'reason': instance.reason,
};

const _$OrgCodeEnumMap = {
  OrgCode.POLICE: 'POLICE',
  OrgCode.FSL: 'FSL',
  OrgCode.COURT: 'COURT',
};
