// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'enroll_code_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$EnrollCodeRequestCWProxy {
  EnrollCodeRequest userId(String userId);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `EnrollCodeRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// EnrollCodeRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  EnrollCodeRequest call({String userId});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfEnrollCodeRequest.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfEnrollCodeRequest.copyWith.fieldName(...)`
class _$EnrollCodeRequestCWProxyImpl implements _$EnrollCodeRequestCWProxy {
  const _$EnrollCodeRequestCWProxyImpl(this._value);

  final EnrollCodeRequest _value;

  @override
  EnrollCodeRequest userId(String userId) => this(userId: userId);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `EnrollCodeRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// EnrollCodeRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  EnrollCodeRequest call({Object? userId = const $CopyWithPlaceholder()}) {
    return EnrollCodeRequest(
      userId: userId == const $CopyWithPlaceholder()
          ? _value.userId
          // ignore: cast_nullable_to_non_nullable
          : userId as String,
    );
  }
}

extension $EnrollCodeRequestCopyWith on EnrollCodeRequest {
  /// Returns a callable class that can be used as follows: `instanceOfEnrollCodeRequest.copyWith(...)` or like so:`instanceOfEnrollCodeRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$EnrollCodeRequestCWProxy get copyWith =>
      _$EnrollCodeRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EnrollCodeRequest _$EnrollCodeRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('EnrollCodeRequest', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['userId']);
      final val = EnrollCodeRequest(
        userId: $checkedConvert('userId', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$EnrollCodeRequestToJson(EnrollCodeRequest instance) =>
    <String, dynamic>{'userId': instance.userId};
