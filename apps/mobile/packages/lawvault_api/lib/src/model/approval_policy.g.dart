// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'approval_policy.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ApprovalPolicyCWProxy {
  ApprovalPolicy kind(ApprovalKind kind);

  ApprovalPolicy requiredApprovers(int requiredApprovers);

  ApprovalPolicy ttlHours(int ttlHours);

  ApprovalPolicy minimumApprovers(int minimumApprovers);

  ApprovalPolicy updatedAt(DateTime updatedAt);

  ApprovalPolicy updatedBy(PersonRef? updatedBy);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ApprovalPolicy(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ApprovalPolicy(...).copyWith(id: 12, name: "My name")
  /// ````
  ApprovalPolicy call({
    ApprovalKind kind,
    int requiredApprovers,
    int ttlHours,
    int minimumApprovers,
    DateTime updatedAt,
    PersonRef? updatedBy,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfApprovalPolicy.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfApprovalPolicy.copyWith.fieldName(...)`
class _$ApprovalPolicyCWProxyImpl implements _$ApprovalPolicyCWProxy {
  const _$ApprovalPolicyCWProxyImpl(this._value);

  final ApprovalPolicy _value;

  @override
  ApprovalPolicy kind(ApprovalKind kind) => this(kind: kind);

  @override
  ApprovalPolicy requiredApprovers(int requiredApprovers) =>
      this(requiredApprovers: requiredApprovers);

  @override
  ApprovalPolicy ttlHours(int ttlHours) => this(ttlHours: ttlHours);

  @override
  ApprovalPolicy minimumApprovers(int minimumApprovers) =>
      this(minimumApprovers: minimumApprovers);

  @override
  ApprovalPolicy updatedAt(DateTime updatedAt) => this(updatedAt: updatedAt);

  @override
  ApprovalPolicy updatedBy(PersonRef? updatedBy) => this(updatedBy: updatedBy);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ApprovalPolicy(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ApprovalPolicy(...).copyWith(id: 12, name: "My name")
  /// ````
  ApprovalPolicy call({
    Object? kind = const $CopyWithPlaceholder(),
    Object? requiredApprovers = const $CopyWithPlaceholder(),
    Object? ttlHours = const $CopyWithPlaceholder(),
    Object? minimumApprovers = const $CopyWithPlaceholder(),
    Object? updatedAt = const $CopyWithPlaceholder(),
    Object? updatedBy = const $CopyWithPlaceholder(),
  }) {
    return ApprovalPolicy(
      kind: kind == const $CopyWithPlaceholder()
          ? _value.kind
          // ignore: cast_nullable_to_non_nullable
          : kind as ApprovalKind,
      requiredApprovers: requiredApprovers == const $CopyWithPlaceholder()
          ? _value.requiredApprovers
          // ignore: cast_nullable_to_non_nullable
          : requiredApprovers as int,
      ttlHours: ttlHours == const $CopyWithPlaceholder()
          ? _value.ttlHours
          // ignore: cast_nullable_to_non_nullable
          : ttlHours as int,
      minimumApprovers: minimumApprovers == const $CopyWithPlaceholder()
          ? _value.minimumApprovers
          // ignore: cast_nullable_to_non_nullable
          : minimumApprovers as int,
      updatedAt: updatedAt == const $CopyWithPlaceholder()
          ? _value.updatedAt
          // ignore: cast_nullable_to_non_nullable
          : updatedAt as DateTime,
      updatedBy: updatedBy == const $CopyWithPlaceholder()
          ? _value.updatedBy
          // ignore: cast_nullable_to_non_nullable
          : updatedBy as PersonRef?,
    );
  }
}

extension $ApprovalPolicyCopyWith on ApprovalPolicy {
  /// Returns a callable class that can be used as follows: `instanceOfApprovalPolicy.copyWith(...)` or like so:`instanceOfApprovalPolicy.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ApprovalPolicyCWProxy get copyWith => _$ApprovalPolicyCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ApprovalPolicy _$ApprovalPolicyFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ApprovalPolicy', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'kind',
      'requiredApprovers',
      'ttlHours',
      'minimumApprovers',
      'updatedAt',
      'updatedBy',
    ],
  );
  final val = ApprovalPolicy(
    kind: $checkedConvert('kind', (v) => $enumDecode(_$ApprovalKindEnumMap, v)),
    requiredApprovers: $checkedConvert(
      'requiredApprovers',
      (v) => (v as num).toInt(),
    ),
    ttlHours: $checkedConvert('ttlHours', (v) => (v as num).toInt()),
    minimumApprovers: $checkedConvert(
      'minimumApprovers',
      (v) => (v as num).toInt(),
    ),
    updatedAt: $checkedConvert('updatedAt', (v) => DateTime.parse(v as String)),
    updatedBy: $checkedConvert(
      'updatedBy',
      (v) => v == null ? null : PersonRef.fromJson(v as Map<String, dynamic>),
    ),
  );
  return val;
});

Map<String, dynamic> _$ApprovalPolicyToJson(ApprovalPolicy instance) =>
    <String, dynamic>{
      'kind': _$ApprovalKindEnumMap[instance.kind]!,
      'requiredApprovers': instance.requiredApprovers,
      'ttlHours': instance.ttlHours,
      'minimumApprovers': instance.minimumApprovers,
      'updatedAt': instance.updatedAt.toIso8601String(),
      'updatedBy': instance.updatedBy?.toJson(),
    };

const _$ApprovalKindEnumMap = {
  ApprovalKind.TRANSFER: 'TRANSFER',
  ApprovalKind.LEGAL_HOLD_SET: 'LEGAL_HOLD_SET',
  ApprovalKind.LEGAL_HOLD_RELEASE: 'LEGAL_HOLD_RELEASE',
  ApprovalKind.DISPOSITION: 'DISPOSITION',
  ApprovalKind.SEALED_ACCESS: 'SEALED_ACCESS',
};
