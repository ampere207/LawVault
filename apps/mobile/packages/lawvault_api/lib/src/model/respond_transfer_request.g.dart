// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'respond_transfer_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RespondTransferRequestCWProxy {
  RespondTransferRequest reason(String? reason);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RespondTransferRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RespondTransferRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  RespondTransferRequest call({String? reason});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRespondTransferRequest.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRespondTransferRequest.copyWith.fieldName(...)`
class _$RespondTransferRequestCWProxyImpl
    implements _$RespondTransferRequestCWProxy {
  const _$RespondTransferRequestCWProxyImpl(this._value);

  final RespondTransferRequest _value;

  @override
  RespondTransferRequest reason(String? reason) => this(reason: reason);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RespondTransferRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RespondTransferRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  RespondTransferRequest call({Object? reason = const $CopyWithPlaceholder()}) {
    return RespondTransferRequest(
      reason: reason == const $CopyWithPlaceholder()
          ? _value.reason
          // ignore: cast_nullable_to_non_nullable
          : reason as String?,
    );
  }
}

extension $RespondTransferRequestCopyWith on RespondTransferRequest {
  /// Returns a callable class that can be used as follows: `instanceOfRespondTransferRequest.copyWith(...)` or like so:`instanceOfRespondTransferRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RespondTransferRequestCWProxy get copyWith =>
      _$RespondTransferRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RespondTransferRequest _$RespondTransferRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('RespondTransferRequest', json, ($checkedConvert) {
  final val = RespondTransferRequest(
    reason: $checkedConvert('reason', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$RespondTransferRequestToJson(
  RespondTransferRequest instance,
) => <String, dynamic>{'reason': ?instance.reason};
