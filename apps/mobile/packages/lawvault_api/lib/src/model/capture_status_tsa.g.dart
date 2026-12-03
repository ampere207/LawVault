// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'capture_status_tsa.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CaptureStatusTsaCWProxy {
  CaptureStatusTsa genTime(DateTime genTime);

  CaptureStatusTsa tsaName(String tsaName);

  CaptureStatusTsa verified(bool verified);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CaptureStatusTsa(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CaptureStatusTsa(...).copyWith(id: 12, name: "My name")
  /// ````
  CaptureStatusTsa call({DateTime genTime, String tsaName, bool verified});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCaptureStatusTsa.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCaptureStatusTsa.copyWith.fieldName(...)`
class _$CaptureStatusTsaCWProxyImpl implements _$CaptureStatusTsaCWProxy {
  const _$CaptureStatusTsaCWProxyImpl(this._value);

  final CaptureStatusTsa _value;

  @override
  CaptureStatusTsa genTime(DateTime genTime) => this(genTime: genTime);

  @override
  CaptureStatusTsa tsaName(String tsaName) => this(tsaName: tsaName);

  @override
  CaptureStatusTsa verified(bool verified) => this(verified: verified);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CaptureStatusTsa(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CaptureStatusTsa(...).copyWith(id: 12, name: "My name")
  /// ````
  CaptureStatusTsa call({
    Object? genTime = const $CopyWithPlaceholder(),
    Object? tsaName = const $CopyWithPlaceholder(),
    Object? verified = const $CopyWithPlaceholder(),
  }) {
    return CaptureStatusTsa(
      genTime: genTime == const $CopyWithPlaceholder()
          ? _value.genTime
          // ignore: cast_nullable_to_non_nullable
          : genTime as DateTime,
      tsaName: tsaName == const $CopyWithPlaceholder()
          ? _value.tsaName
          // ignore: cast_nullable_to_non_nullable
          : tsaName as String,
      verified: verified == const $CopyWithPlaceholder()
          ? _value.verified
          // ignore: cast_nullable_to_non_nullable
          : verified as bool,
    );
  }
}

extension $CaptureStatusTsaCopyWith on CaptureStatusTsa {
  /// Returns a callable class that can be used as follows: `instanceOfCaptureStatusTsa.copyWith(...)` or like so:`instanceOfCaptureStatusTsa.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CaptureStatusTsaCWProxy get copyWith => _$CaptureStatusTsaCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CaptureStatusTsa _$CaptureStatusTsaFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CaptureStatusTsa', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['genTime', 'tsaName', 'verified']);
      final val = CaptureStatusTsa(
        genTime: $checkedConvert('genTime', (v) => DateTime.parse(v as String)),
        tsaName: $checkedConvert('tsaName', (v) => v as String),
        verified: $checkedConvert('verified', (v) => v as bool),
      );
      return val;
    });

Map<String, dynamic> _$CaptureStatusTsaToJson(CaptureStatusTsa instance) =>
    <String, dynamic>{
      'genTime': instance.genTime.toIso8601String(),
      'tsaName': instance.tsaName,
      'verified': instance.verified,
    };
