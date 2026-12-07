// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_approval_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CreateApprovalRequestCWProxy {
  CreateApprovalRequest kind(ApprovalKind kind);

  CreateApprovalRequest evidenceId(String evidenceId);

  CreateApprovalRequest toOrg(OrgCode? toOrg);

  CreateApprovalRequest reason(String reason);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CreateApprovalRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CreateApprovalRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  CreateApprovalRequest call({
    ApprovalKind kind,
    String evidenceId,
    OrgCode? toOrg,
    String reason,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCreateApprovalRequest.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCreateApprovalRequest.copyWith.fieldName(...)`
class _$CreateApprovalRequestCWProxyImpl
    implements _$CreateApprovalRequestCWProxy {
  const _$CreateApprovalRequestCWProxyImpl(this._value);

  final CreateApprovalRequest _value;

  @override
  CreateApprovalRequest kind(ApprovalKind kind) => this(kind: kind);

  @override
  CreateApprovalRequest evidenceId(String evidenceId) =>
      this(evidenceId: evidenceId);

  @override
  CreateApprovalRequest toOrg(OrgCode? toOrg) => this(toOrg: toOrg);

  @override
  CreateApprovalRequest reason(String reason) => this(reason: reason);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CreateApprovalRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CreateApprovalRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  CreateApprovalRequest call({
    Object? kind = const $CopyWithPlaceholder(),
    Object? evidenceId = const $CopyWithPlaceholder(),
    Object? toOrg = const $CopyWithPlaceholder(),
    Object? reason = const $CopyWithPlaceholder(),
  }) {
    return CreateApprovalRequest(
      kind: kind == const $CopyWithPlaceholder()
          ? _value.kind
          // ignore: cast_nullable_to_non_nullable
          : kind as ApprovalKind,
      evidenceId: evidenceId == const $CopyWithPlaceholder()
          ? _value.evidenceId
          // ignore: cast_nullable_to_non_nullable
          : evidenceId as String,
      toOrg: toOrg == const $CopyWithPlaceholder()
          ? _value.toOrg
          // ignore: cast_nullable_to_non_nullable
          : toOrg as OrgCode?,
      reason: reason == const $CopyWithPlaceholder()
          ? _value.reason
          // ignore: cast_nullable_to_non_nullable
          : reason as String,
    );
  }
}

extension $CreateApprovalRequestCopyWith on CreateApprovalRequest {
  /// Returns a callable class that can be used as follows: `instanceOfCreateApprovalRequest.copyWith(...)` or like so:`instanceOfCreateApprovalRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CreateApprovalRequestCWProxy get copyWith =>
      _$CreateApprovalRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreateApprovalRequest _$CreateApprovalRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CreateApprovalRequest', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['kind', 'evidenceId', 'reason']);
  final val = CreateApprovalRequest(
    kind: $checkedConvert('kind', (v) => $enumDecode(_$ApprovalKindEnumMap, v)),
    evidenceId: $checkedConvert('evidenceId', (v) => v as String),
    toOrg: $checkedConvert(
      'toOrg',
      (v) => $enumDecodeNullable(_$OrgCodeEnumMap, v),
    ),
    reason: $checkedConvert('reason', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$CreateApprovalRequestToJson(
  CreateApprovalRequest instance,
) => <String, dynamic>{
  'kind': _$ApprovalKindEnumMap[instance.kind]!,
  'evidenceId': instance.evidenceId,
  'toOrg': ?_$OrgCodeEnumMap[instance.toOrg],
  'reason': instance.reason,
};

const _$ApprovalKindEnumMap = {
  ApprovalKind.TRANSFER: 'TRANSFER',
  ApprovalKind.LEGAL_HOLD_SET: 'LEGAL_HOLD_SET',
  ApprovalKind.LEGAL_HOLD_RELEASE: 'LEGAL_HOLD_RELEASE',
  ApprovalKind.DISPOSITION: 'DISPOSITION',
  ApprovalKind.SEALED_ACCESS: 'SEALED_ACCESS',
};

const _$OrgCodeEnumMap = {
  OrgCode.POLICE: 'POLICE',
  OrgCode.FSL: 'FSL',
  OrgCode.COURT: 'COURT',
};
