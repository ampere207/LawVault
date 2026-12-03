// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'public_verification_last_integrity_check.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PublicVerificationLastIntegrityCheckCWProxy {
  PublicVerificationLastIntegrityCheck result(
    PublicVerificationLastIntegrityCheckResultEnum result,
  );

  PublicVerificationLastIntegrityCheck checkedAt(DateTime checkedAt);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PublicVerificationLastIntegrityCheck(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PublicVerificationLastIntegrityCheck(...).copyWith(id: 12, name: "My name")
  /// ````
  PublicVerificationLastIntegrityCheck call({
    PublicVerificationLastIntegrityCheckResultEnum result,
    DateTime checkedAt,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfPublicVerificationLastIntegrityCheck.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfPublicVerificationLastIntegrityCheck.copyWith.fieldName(...)`
class _$PublicVerificationLastIntegrityCheckCWProxyImpl
    implements _$PublicVerificationLastIntegrityCheckCWProxy {
  const _$PublicVerificationLastIntegrityCheckCWProxyImpl(this._value);

  final PublicVerificationLastIntegrityCheck _value;

  @override
  PublicVerificationLastIntegrityCheck result(
    PublicVerificationLastIntegrityCheckResultEnum result,
  ) => this(result: result);

  @override
  PublicVerificationLastIntegrityCheck checkedAt(DateTime checkedAt) =>
      this(checkedAt: checkedAt);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PublicVerificationLastIntegrityCheck(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PublicVerificationLastIntegrityCheck(...).copyWith(id: 12, name: "My name")
  /// ````
  PublicVerificationLastIntegrityCheck call({
    Object? result = const $CopyWithPlaceholder(),
    Object? checkedAt = const $CopyWithPlaceholder(),
  }) {
    return PublicVerificationLastIntegrityCheck(
      result: result == const $CopyWithPlaceholder()
          ? _value.result
          // ignore: cast_nullable_to_non_nullable
          : result as PublicVerificationLastIntegrityCheckResultEnum,
      checkedAt: checkedAt == const $CopyWithPlaceholder()
          ? _value.checkedAt
          // ignore: cast_nullable_to_non_nullable
          : checkedAt as DateTime,
    );
  }
}

extension $PublicVerificationLastIntegrityCheckCopyWith
    on PublicVerificationLastIntegrityCheck {
  /// Returns a callable class that can be used as follows: `instanceOfPublicVerificationLastIntegrityCheck.copyWith(...)` or like so:`instanceOfPublicVerificationLastIntegrityCheck.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PublicVerificationLastIntegrityCheckCWProxy get copyWith =>
      _$PublicVerificationLastIntegrityCheckCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PublicVerificationLastIntegrityCheck
_$PublicVerificationLastIntegrityCheckFromJson(Map<String, dynamic> json) =>
    $checkedCreate('PublicVerificationLastIntegrityCheck', json, (
      $checkedConvert,
    ) {
      $checkKeys(json, requiredKeys: const ['result', 'checkedAt']);
      final val = PublicVerificationLastIntegrityCheck(
        result: $checkedConvert(
          'result',
          (v) => $enumDecode(
            _$PublicVerificationLastIntegrityCheckResultEnumEnumMap,
            v,
          ),
        ),
        checkedAt: $checkedConvert(
          'checkedAt',
          (v) => DateTime.parse(v as String),
        ),
      );
      return val;
    });

Map<String, dynamic> _$PublicVerificationLastIntegrityCheckToJson(
  PublicVerificationLastIntegrityCheck instance,
) => <String, dynamic>{
  'result':
      _$PublicVerificationLastIntegrityCheckResultEnumEnumMap[instance.result]!,
  'checkedAt': instance.checkedAt.toIso8601String(),
};

const _$PublicVerificationLastIntegrityCheckResultEnumEnumMap = {
  PublicVerificationLastIntegrityCheckResultEnum.PASS: 'PASS',
  PublicVerificationLastIntegrityCheckResultEnum.FAIL: 'FAIL',
  PublicVerificationLastIntegrityCheckResultEnum.UNAVAILABLE: 'UNAVAILABLE',
};
