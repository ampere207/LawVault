// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'enroll_code.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$EnrollCodeCWProxy {
  EnrollCode code(String code);

  EnrollCode userId(String userId);

  EnrollCode expiresAt(DateTime expiresAt);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `EnrollCode(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// EnrollCode(...).copyWith(id: 12, name: "My name")
  /// ````
  EnrollCode call({String code, String userId, DateTime expiresAt});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfEnrollCode.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfEnrollCode.copyWith.fieldName(...)`
class _$EnrollCodeCWProxyImpl implements _$EnrollCodeCWProxy {
  const _$EnrollCodeCWProxyImpl(this._value);

  final EnrollCode _value;

  @override
  EnrollCode code(String code) => this(code: code);

  @override
  EnrollCode userId(String userId) => this(userId: userId);

  @override
  EnrollCode expiresAt(DateTime expiresAt) => this(expiresAt: expiresAt);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `EnrollCode(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// EnrollCode(...).copyWith(id: 12, name: "My name")
  /// ````
  EnrollCode call({
    Object? code = const $CopyWithPlaceholder(),
    Object? userId = const $CopyWithPlaceholder(),
    Object? expiresAt = const $CopyWithPlaceholder(),
  }) {
    return EnrollCode(
      code: code == const $CopyWithPlaceholder()
          ? _value.code
          // ignore: cast_nullable_to_non_nullable
          : code as String,
      userId: userId == const $CopyWithPlaceholder()
          ? _value.userId
          // ignore: cast_nullable_to_non_nullable
          : userId as String,
      expiresAt: expiresAt == const $CopyWithPlaceholder()
          ? _value.expiresAt
          // ignore: cast_nullable_to_non_nullable
          : expiresAt as DateTime,
    );
  }
}

extension $EnrollCodeCopyWith on EnrollCode {
  /// Returns a callable class that can be used as follows: `instanceOfEnrollCode.copyWith(...)` or like so:`instanceOfEnrollCode.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$EnrollCodeCWProxy get copyWith => _$EnrollCodeCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EnrollCode _$EnrollCodeFromJson(Map<String, dynamic> json) =>
    $checkedCreate('EnrollCode', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['code', 'userId', 'expiresAt']);
      final val = EnrollCode(
        code: $checkedConvert('code', (v) => v as String),
        userId: $checkedConvert('userId', (v) => v as String),
        expiresAt: $checkedConvert(
          'expiresAt',
          (v) => DateTime.parse(v as String),
        ),
      );
      return val;
    });

Map<String, dynamic> _$EnrollCodeToJson(EnrollCode instance) =>
    <String, dynamic>{
      'code': instance.code,
      'userId': instance.userId,
      'expiresAt': instance.expiresAt.toIso8601String(),
    };
