// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'verify_evidence_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$VerifyEvidenceResponseCWProxy {
  VerifyEvidenceResponse integrity(IntegrityState integrity);

  VerifyEvidenceResponse checks(List<IntegrityCheck> checks);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `VerifyEvidenceResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// VerifyEvidenceResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  VerifyEvidenceResponse call({
    IntegrityState integrity,
    List<IntegrityCheck> checks,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfVerifyEvidenceResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfVerifyEvidenceResponse.copyWith.fieldName(...)`
class _$VerifyEvidenceResponseCWProxyImpl
    implements _$VerifyEvidenceResponseCWProxy {
  const _$VerifyEvidenceResponseCWProxyImpl(this._value);

  final VerifyEvidenceResponse _value;

  @override
  VerifyEvidenceResponse integrity(IntegrityState integrity) =>
      this(integrity: integrity);

  @override
  VerifyEvidenceResponse checks(List<IntegrityCheck> checks) =>
      this(checks: checks);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `VerifyEvidenceResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// VerifyEvidenceResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  VerifyEvidenceResponse call({
    Object? integrity = const $CopyWithPlaceholder(),
    Object? checks = const $CopyWithPlaceholder(),
  }) {
    return VerifyEvidenceResponse(
      integrity: integrity == const $CopyWithPlaceholder()
          ? _value.integrity
          // ignore: cast_nullable_to_non_nullable
          : integrity as IntegrityState,
      checks: checks == const $CopyWithPlaceholder()
          ? _value.checks
          // ignore: cast_nullable_to_non_nullable
          : checks as List<IntegrityCheck>,
    );
  }
}

extension $VerifyEvidenceResponseCopyWith on VerifyEvidenceResponse {
  /// Returns a callable class that can be used as follows: `instanceOfVerifyEvidenceResponse.copyWith(...)` or like so:`instanceOfVerifyEvidenceResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$VerifyEvidenceResponseCWProxy get copyWith =>
      _$VerifyEvidenceResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

VerifyEvidenceResponse _$VerifyEvidenceResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('VerifyEvidenceResponse', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['integrity', 'checks']);
  final val = VerifyEvidenceResponse(
    integrity: $checkedConvert(
      'integrity',
      (v) => $enumDecode(_$IntegrityStateEnumMap, v),
    ),
    checks: $checkedConvert(
      'checks',
      (v) => (v as List<dynamic>)
          .map((e) => IntegrityCheck.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$VerifyEvidenceResponseToJson(
  VerifyEvidenceResponse instance,
) => <String, dynamic>{
  'integrity': _$IntegrityStateEnumMap[instance.integrity]!,
  'checks': instance.checks.map((e) => e.toJson()).toList(),
};

const _$IntegrityStateEnumMap = {
  IntegrityState.VERIFIED: 'VERIFIED',
  IntegrityState.UNVERIFIED: 'UNVERIFIED',
  IntegrityState.MISMATCH: 'MISMATCH',
  IntegrityState.UNAVAILABLE: 'UNAVAILABLE',
};
