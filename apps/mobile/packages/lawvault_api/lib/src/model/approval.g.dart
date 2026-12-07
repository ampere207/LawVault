// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'approval.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ApprovalCWProxy {
  Approval id(String id);

  Approval kind(ApprovalKind kind);

  Approval status(ApprovalStatus status);

  Approval evidence(ApprovalEvidence evidence);

  Approval caseCode(String caseCode);

  Approval requester(PersonRef? requester);

  Approval toOrg(OrgCode? toOrg);

  Approval reason(String reason);

  Approval required_(int required_);

  Approval approvedCount(int approvedCount);

  Approval decisions(List<ApprovalDecisionsInner> decisions);

  Approval expiresAt(DateTime expiresAt);

  Approval createdAt(DateTime createdAt);

  Approval ledgerTxId(String ledgerTxId);

  Approval can(ApprovalCan can);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Approval(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Approval(...).copyWith(id: 12, name: "My name")
  /// ````
  Approval call({
    String id,
    ApprovalKind kind,
    ApprovalStatus status,
    ApprovalEvidence evidence,
    String caseCode,
    PersonRef? requester,
    OrgCode? toOrg,
    String reason,
    int required_,
    int approvedCount,
    List<ApprovalDecisionsInner> decisions,
    DateTime expiresAt,
    DateTime createdAt,
    String ledgerTxId,
    ApprovalCan can,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfApproval.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfApproval.copyWith.fieldName(...)`
class _$ApprovalCWProxyImpl implements _$ApprovalCWProxy {
  const _$ApprovalCWProxyImpl(this._value);

  final Approval _value;

  @override
  Approval id(String id) => this(id: id);

  @override
  Approval kind(ApprovalKind kind) => this(kind: kind);

  @override
  Approval status(ApprovalStatus status) => this(status: status);

  @override
  Approval evidence(ApprovalEvidence evidence) => this(evidence: evidence);

  @override
  Approval caseCode(String caseCode) => this(caseCode: caseCode);

  @override
  Approval requester(PersonRef? requester) => this(requester: requester);

  @override
  Approval toOrg(OrgCode? toOrg) => this(toOrg: toOrg);

  @override
  Approval reason(String reason) => this(reason: reason);

  @override
  Approval required_(int required_) => this(required_: required_);

  @override
  Approval approvedCount(int approvedCount) =>
      this(approvedCount: approvedCount);

  @override
  Approval decisions(List<ApprovalDecisionsInner> decisions) =>
      this(decisions: decisions);

  @override
  Approval expiresAt(DateTime expiresAt) => this(expiresAt: expiresAt);

  @override
  Approval createdAt(DateTime createdAt) => this(createdAt: createdAt);

  @override
  Approval ledgerTxId(String ledgerTxId) => this(ledgerTxId: ledgerTxId);

  @override
  Approval can(ApprovalCan can) => this(can: can);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Approval(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Approval(...).copyWith(id: 12, name: "My name")
  /// ````
  Approval call({
    Object? id = const $CopyWithPlaceholder(),
    Object? kind = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? evidence = const $CopyWithPlaceholder(),
    Object? caseCode = const $CopyWithPlaceholder(),
    Object? requester = const $CopyWithPlaceholder(),
    Object? toOrg = const $CopyWithPlaceholder(),
    Object? reason = const $CopyWithPlaceholder(),
    Object? required_ = const $CopyWithPlaceholder(),
    Object? approvedCount = const $CopyWithPlaceholder(),
    Object? decisions = const $CopyWithPlaceholder(),
    Object? expiresAt = const $CopyWithPlaceholder(),
    Object? createdAt = const $CopyWithPlaceholder(),
    Object? ledgerTxId = const $CopyWithPlaceholder(),
    Object? can = const $CopyWithPlaceholder(),
  }) {
    return Approval(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      kind: kind == const $CopyWithPlaceholder()
          ? _value.kind
          // ignore: cast_nullable_to_non_nullable
          : kind as ApprovalKind,
      status: status == const $CopyWithPlaceholder()
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as ApprovalStatus,
      evidence: evidence == const $CopyWithPlaceholder()
          ? _value.evidence
          // ignore: cast_nullable_to_non_nullable
          : evidence as ApprovalEvidence,
      caseCode: caseCode == const $CopyWithPlaceholder()
          ? _value.caseCode
          // ignore: cast_nullable_to_non_nullable
          : caseCode as String,
      requester: requester == const $CopyWithPlaceholder()
          ? _value.requester
          // ignore: cast_nullable_to_non_nullable
          : requester as PersonRef?,
      toOrg: toOrg == const $CopyWithPlaceholder()
          ? _value.toOrg
          // ignore: cast_nullable_to_non_nullable
          : toOrg as OrgCode?,
      reason: reason == const $CopyWithPlaceholder()
          ? _value.reason
          // ignore: cast_nullable_to_non_nullable
          : reason as String,
      required_: required_ == const $CopyWithPlaceholder()
          ? _value.required_
          // ignore: cast_nullable_to_non_nullable
          : required_ as int,
      approvedCount: approvedCount == const $CopyWithPlaceholder()
          ? _value.approvedCount
          // ignore: cast_nullable_to_non_nullable
          : approvedCount as int,
      decisions: decisions == const $CopyWithPlaceholder()
          ? _value.decisions
          // ignore: cast_nullable_to_non_nullable
          : decisions as List<ApprovalDecisionsInner>,
      expiresAt: expiresAt == const $CopyWithPlaceholder()
          ? _value.expiresAt
          // ignore: cast_nullable_to_non_nullable
          : expiresAt as DateTime,
      createdAt: createdAt == const $CopyWithPlaceholder()
          ? _value.createdAt
          // ignore: cast_nullable_to_non_nullable
          : createdAt as DateTime,
      ledgerTxId: ledgerTxId == const $CopyWithPlaceholder()
          ? _value.ledgerTxId
          // ignore: cast_nullable_to_non_nullable
          : ledgerTxId as String,
      can: can == const $CopyWithPlaceholder()
          ? _value.can
          // ignore: cast_nullable_to_non_nullable
          : can as ApprovalCan,
    );
  }
}

extension $ApprovalCopyWith on Approval {
  /// Returns a callable class that can be used as follows: `instanceOfApproval.copyWith(...)` or like so:`instanceOfApproval.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ApprovalCWProxy get copyWith => _$ApprovalCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Approval _$ApprovalFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('Approval', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'kind',
      'status',
      'evidence',
      'caseCode',
      'requester',
      'toOrg',
      'reason',
      'required',
      'approvedCount',
      'decisions',
      'expiresAt',
      'createdAt',
      'ledgerTxId',
      'can',
    ],
  );
  final val = Approval(
    id: $checkedConvert('id', (v) => v as String),
    kind: $checkedConvert('kind', (v) => $enumDecode(_$ApprovalKindEnumMap, v)),
    status: $checkedConvert(
      'status',
      (v) => $enumDecode(_$ApprovalStatusEnumMap, v),
    ),
    evidence: $checkedConvert(
      'evidence',
      (v) => ApprovalEvidence.fromJson(v as Map<String, dynamic>),
    ),
    caseCode: $checkedConvert('caseCode', (v) => v as String),
    requester: $checkedConvert(
      'requester',
      (v) => v == null ? null : PersonRef.fromJson(v as Map<String, dynamic>),
    ),
    toOrg: $checkedConvert(
      'toOrg',
      (v) => $enumDecodeNullable(_$OrgCodeEnumMap, v),
    ),
    reason: $checkedConvert('reason', (v) => v as String),
    required_: $checkedConvert('required', (v) => (v as num).toInt()),
    approvedCount: $checkedConvert('approvedCount', (v) => (v as num).toInt()),
    decisions: $checkedConvert(
      'decisions',
      (v) => (v as List<dynamic>)
          .map(
            (e) => ApprovalDecisionsInner.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    ),
    expiresAt: $checkedConvert('expiresAt', (v) => DateTime.parse(v as String)),
    createdAt: $checkedConvert('createdAt', (v) => DateTime.parse(v as String)),
    ledgerTxId: $checkedConvert('ledgerTxId', (v) => v as String),
    can: $checkedConvert(
      'can',
      (v) => ApprovalCan.fromJson(v as Map<String, dynamic>),
    ),
  );
  return val;
}, fieldKeyMap: const {'required_': 'required'});

Map<String, dynamic> _$ApprovalToJson(Approval instance) => <String, dynamic>{
  'id': instance.id,
  'kind': _$ApprovalKindEnumMap[instance.kind]!,
  'status': _$ApprovalStatusEnumMap[instance.status]!,
  'evidence': instance.evidence.toJson(),
  'caseCode': instance.caseCode,
  'requester': instance.requester?.toJson(),
  'toOrg': _$OrgCodeEnumMap[instance.toOrg],
  'reason': instance.reason,
  'required': instance.required_,
  'approvedCount': instance.approvedCount,
  'decisions': instance.decisions.map((e) => e.toJson()).toList(),
  'expiresAt': instance.expiresAt.toIso8601String(),
  'createdAt': instance.createdAt.toIso8601String(),
  'ledgerTxId': instance.ledgerTxId,
  'can': instance.can.toJson(),
};

const _$ApprovalKindEnumMap = {
  ApprovalKind.TRANSFER: 'TRANSFER',
  ApprovalKind.LEGAL_HOLD_SET: 'LEGAL_HOLD_SET',
  ApprovalKind.LEGAL_HOLD_RELEASE: 'LEGAL_HOLD_RELEASE',
  ApprovalKind.DISPOSITION: 'DISPOSITION',
  ApprovalKind.SEALED_ACCESS: 'SEALED_ACCESS',
};

const _$ApprovalStatusEnumMap = {
  ApprovalStatus.PENDING: 'PENDING',
  ApprovalStatus.APPROVED: 'APPROVED',
  ApprovalStatus.REJECTED: 'REJECTED',
  ApprovalStatus.CANCELLED: 'CANCELLED',
  ApprovalStatus.EXECUTED: 'EXECUTED',
  ApprovalStatus.EXPIRED: 'EXPIRED',
};

const _$OrgCodeEnumMap = {
  OrgCode.POLICE: 'POLICE',
  OrgCode.FSL: 'FSL',
  OrgCode.COURT: 'COURT',
};
