// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tsa_check.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$TsaCheckCWProxy {
  TsaCheck evidenceId(String evidenceId);

  TsaCheck sha256(String sha256);

  TsaCheck tsaName(String tsaName);

  TsaCheck genTime(DateTime genTime);

  TsaCheck tokenSha256(String tokenSha256);

  TsaCheck verified(bool verified);

  TsaCheck detail(String? detail);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `TsaCheck(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// TsaCheck(...).copyWith(id: 12, name: "My name")
  /// ````
  TsaCheck call({
    String evidenceId,
    String sha256,
    String tsaName,
    DateTime genTime,
    String tokenSha256,
    bool verified,
    String? detail,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfTsaCheck.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfTsaCheck.copyWith.fieldName(...)`
class _$TsaCheckCWProxyImpl implements _$TsaCheckCWProxy {
  const _$TsaCheckCWProxyImpl(this._value);

  final TsaCheck _value;

  @override
  TsaCheck evidenceId(String evidenceId) => this(evidenceId: evidenceId);

  @override
  TsaCheck sha256(String sha256) => this(sha256: sha256);

  @override
  TsaCheck tsaName(String tsaName) => this(tsaName: tsaName);

  @override
  TsaCheck genTime(DateTime genTime) => this(genTime: genTime);

  @override
  TsaCheck tokenSha256(String tokenSha256) => this(tokenSha256: tokenSha256);

  @override
  TsaCheck verified(bool verified) => this(verified: verified);

  @override
  TsaCheck detail(String? detail) => this(detail: detail);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `TsaCheck(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// TsaCheck(...).copyWith(id: 12, name: "My name")
  /// ````
  TsaCheck call({
    Object? evidenceId = const $CopyWithPlaceholder(),
    Object? sha256 = const $CopyWithPlaceholder(),
    Object? tsaName = const $CopyWithPlaceholder(),
    Object? genTime = const $CopyWithPlaceholder(),
    Object? tokenSha256 = const $CopyWithPlaceholder(),
    Object? verified = const $CopyWithPlaceholder(),
    Object? detail = const $CopyWithPlaceholder(),
  }) {
    return TsaCheck(
      evidenceId: evidenceId == const $CopyWithPlaceholder()
          ? _value.evidenceId
          // ignore: cast_nullable_to_non_nullable
          : evidenceId as String,
      sha256: sha256 == const $CopyWithPlaceholder()
          ? _value.sha256
          // ignore: cast_nullable_to_non_nullable
          : sha256 as String,
      tsaName: tsaName == const $CopyWithPlaceholder()
          ? _value.tsaName
          // ignore: cast_nullable_to_non_nullable
          : tsaName as String,
      genTime: genTime == const $CopyWithPlaceholder()
          ? _value.genTime
          // ignore: cast_nullable_to_non_nullable
          : genTime as DateTime,
      tokenSha256: tokenSha256 == const $CopyWithPlaceholder()
          ? _value.tokenSha256
          // ignore: cast_nullable_to_non_nullable
          : tokenSha256 as String,
      verified: verified == const $CopyWithPlaceholder()
          ? _value.verified
          // ignore: cast_nullable_to_non_nullable
          : verified as bool,
      detail: detail == const $CopyWithPlaceholder()
          ? _value.detail
          // ignore: cast_nullable_to_non_nullable
          : detail as String?,
    );
  }
}

extension $TsaCheckCopyWith on TsaCheck {
  /// Returns a callable class that can be used as follows: `instanceOfTsaCheck.copyWith(...)` or like so:`instanceOfTsaCheck.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$TsaCheckCWProxy get copyWith => _$TsaCheckCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TsaCheck _$TsaCheckFromJson(Map<String, dynamic> json) =>
    $checkedCreate('TsaCheck', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'evidenceId',
          'sha256',
          'tsaName',
          'genTime',
          'tokenSha256',
          'verified',
          'detail',
        ],
      );
      final val = TsaCheck(
        evidenceId: $checkedConvert('evidenceId', (v) => v as String),
        sha256: $checkedConvert('sha256', (v) => v as String),
        tsaName: $checkedConvert('tsaName', (v) => v as String),
        genTime: $checkedConvert('genTime', (v) => DateTime.parse(v as String)),
        tokenSha256: $checkedConvert('tokenSha256', (v) => v as String),
        verified: $checkedConvert('verified', (v) => v as bool),
        detail: $checkedConvert('detail', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$TsaCheckToJson(TsaCheck instance) => <String, dynamic>{
  'evidenceId': instance.evidenceId,
  'sha256': instance.sha256,
  'tsaName': instance.tsaName,
  'genTime': instance.genTime.toIso8601String(),
  'tokenSha256': instance.tokenSha256,
  'verified': instance.verified,
  'detail': instance.detail,
};
