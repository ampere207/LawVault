// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reject_transfer_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RejectTransferRequestCWProxy {
  RejectTransferRequest reason(String reason);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RejectTransferRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RejectTransferRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  RejectTransferRequest call({String reason});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRejectTransferRequest.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRejectTransferRequest.copyWith.fieldName(...)`
class _$RejectTransferRequestCWProxyImpl
    implements _$RejectTransferRequestCWProxy {
  const _$RejectTransferRequestCWProxyImpl(this._value);

  final RejectTransferRequest _value;

  @override
  RejectTransferRequest reason(String reason) => this(reason: reason);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RejectTransferRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RejectTransferRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  RejectTransferRequest call({Object? reason = const $CopyWithPlaceholder()}) {
    return RejectTransferRequest(
      reason: reason == const $CopyWithPlaceholder()
          ? _value.reason
          // ignore: cast_nullable_to_non_nullable
          : reason as String,
    );
  }
}

extension $RejectTransferRequestCopyWith on RejectTransferRequest {
  /// Returns a callable class that can be used as follows: `instanceOfRejectTransferRequest.copyWith(...)` or like so:`instanceOfRejectTransferRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RejectTransferRequestCWProxy get copyWith =>
      _$RejectTransferRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RejectTransferRequest _$RejectTransferRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('RejectTransferRequest', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['reason']);
  final val = RejectTransferRequest(
    reason: $checkedConvert('reason', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$RejectTransferRequestToJson(
  RejectTransferRequest instance,
) => <String, dynamic>{'reason': instance.reason};
