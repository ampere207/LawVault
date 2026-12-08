// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recovery_request_body.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RecoveryRequestBodyCWProxy {
  RecoveryRequestBody storageObjectId(String storageObjectId);

  RecoveryRequestBody reason(String reason);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RecoveryRequestBody(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RecoveryRequestBody(...).copyWith(id: 12, name: "My name")
  /// ````
  RecoveryRequestBody call({String storageObjectId, String reason});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRecoveryRequestBody.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRecoveryRequestBody.copyWith.fieldName(...)`
class _$RecoveryRequestBodyCWProxyImpl implements _$RecoveryRequestBodyCWProxy {
  const _$RecoveryRequestBodyCWProxyImpl(this._value);

  final RecoveryRequestBody _value;

  @override
  RecoveryRequestBody storageObjectId(String storageObjectId) =>
      this(storageObjectId: storageObjectId);

  @override
  RecoveryRequestBody reason(String reason) => this(reason: reason);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RecoveryRequestBody(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RecoveryRequestBody(...).copyWith(id: 12, name: "My name")
  /// ````
  RecoveryRequestBody call({
    Object? storageObjectId = const $CopyWithPlaceholder(),
    Object? reason = const $CopyWithPlaceholder(),
  }) {
    return RecoveryRequestBody(
      storageObjectId: storageObjectId == const $CopyWithPlaceholder()
          ? _value.storageObjectId
          // ignore: cast_nullable_to_non_nullable
          : storageObjectId as String,
      reason: reason == const $CopyWithPlaceholder()
          ? _value.reason
          // ignore: cast_nullable_to_non_nullable
          : reason as String,
    );
  }
}

extension $RecoveryRequestBodyCopyWith on RecoveryRequestBody {
  /// Returns a callable class that can be used as follows: `instanceOfRecoveryRequestBody.copyWith(...)` or like so:`instanceOfRecoveryRequestBody.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RecoveryRequestBodyCWProxy get copyWith =>
      _$RecoveryRequestBodyCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RecoveryRequestBody _$RecoveryRequestBodyFromJson(Map<String, dynamic> json) =>
    $checkedCreate('RecoveryRequestBody', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['storageObjectId', 'reason']);
      final val = RecoveryRequestBody(
        storageObjectId: $checkedConvert('storageObjectId', (v) => v as String),
        reason: $checkedConvert('reason', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$RecoveryRequestBodyToJson(
  RecoveryRequestBody instance,
) => <String, dynamic>{
  'storageObjectId': instance.storageObjectId,
  'reason': instance.reason,
};
