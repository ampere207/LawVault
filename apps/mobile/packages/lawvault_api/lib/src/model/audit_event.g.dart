// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'audit_event.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AuditEventCWProxy {
  AuditEvent seq(String seq);

  AuditEvent id(String id);

  AuditEvent actorUserId(String? actorUserId);

  AuditEvent actorOrg(OrgCode? actorOrg);

  AuditEvent actorRoles(List<Role> actorRoles);

  AuditEvent action(String action);

  AuditEvent resourceType(String? resourceType);

  AuditEvent resourceId(String? resourceId);

  AuditEvent caseId(String? caseId);

  AuditEvent result(AuditEventResultEnum result);

  AuditEvent reason(String? reason);

  AuditEvent requestId(String? requestId);

  AuditEvent at(DateTime at);

  AuditEvent prevHash(String prevHash);

  AuditEvent eventHash(String eventHash);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AuditEvent(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AuditEvent(...).copyWith(id: 12, name: "My name")
  /// ````
  AuditEvent call({
    String seq,
    String id,
    String? actorUserId,
    OrgCode? actorOrg,
    List<Role> actorRoles,
    String action,
    String? resourceType,
    String? resourceId,
    String? caseId,
    AuditEventResultEnum result,
    String? reason,
    String? requestId,
    DateTime at,
    String prevHash,
    String eventHash,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfAuditEvent.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfAuditEvent.copyWith.fieldName(...)`
class _$AuditEventCWProxyImpl implements _$AuditEventCWProxy {
  const _$AuditEventCWProxyImpl(this._value);

  final AuditEvent _value;

  @override
  AuditEvent seq(String seq) => this(seq: seq);

  @override
  AuditEvent id(String id) => this(id: id);

  @override
  AuditEvent actorUserId(String? actorUserId) => this(actorUserId: actorUserId);

  @override
  AuditEvent actorOrg(OrgCode? actorOrg) => this(actorOrg: actorOrg);

  @override
  AuditEvent actorRoles(List<Role> actorRoles) => this(actorRoles: actorRoles);

  @override
  AuditEvent action(String action) => this(action: action);

  @override
  AuditEvent resourceType(String? resourceType) =>
      this(resourceType: resourceType);

  @override
  AuditEvent resourceId(String? resourceId) => this(resourceId: resourceId);

  @override
  AuditEvent caseId(String? caseId) => this(caseId: caseId);

  @override
  AuditEvent result(AuditEventResultEnum result) => this(result: result);

  @override
  AuditEvent reason(String? reason) => this(reason: reason);

  @override
  AuditEvent requestId(String? requestId) => this(requestId: requestId);

  @override
  AuditEvent at(DateTime at) => this(at: at);

  @override
  AuditEvent prevHash(String prevHash) => this(prevHash: prevHash);

  @override
  AuditEvent eventHash(String eventHash) => this(eventHash: eventHash);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AuditEvent(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AuditEvent(...).copyWith(id: 12, name: "My name")
  /// ````
  AuditEvent call({
    Object? seq = const $CopyWithPlaceholder(),
    Object? id = const $CopyWithPlaceholder(),
    Object? actorUserId = const $CopyWithPlaceholder(),
    Object? actorOrg = const $CopyWithPlaceholder(),
    Object? actorRoles = const $CopyWithPlaceholder(),
    Object? action = const $CopyWithPlaceholder(),
    Object? resourceType = const $CopyWithPlaceholder(),
    Object? resourceId = const $CopyWithPlaceholder(),
    Object? caseId = const $CopyWithPlaceholder(),
    Object? result = const $CopyWithPlaceholder(),
    Object? reason = const $CopyWithPlaceholder(),
    Object? requestId = const $CopyWithPlaceholder(),
    Object? at = const $CopyWithPlaceholder(),
    Object? prevHash = const $CopyWithPlaceholder(),
    Object? eventHash = const $CopyWithPlaceholder(),
  }) {
    return AuditEvent(
      seq: seq == const $CopyWithPlaceholder()
          ? _value.seq
          // ignore: cast_nullable_to_non_nullable
          : seq as String,
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      actorUserId: actorUserId == const $CopyWithPlaceholder()
          ? _value.actorUserId
          // ignore: cast_nullable_to_non_nullable
          : actorUserId as String?,
      actorOrg: actorOrg == const $CopyWithPlaceholder()
          ? _value.actorOrg
          // ignore: cast_nullable_to_non_nullable
          : actorOrg as OrgCode?,
      actorRoles: actorRoles == const $CopyWithPlaceholder()
          ? _value.actorRoles
          // ignore: cast_nullable_to_non_nullable
          : actorRoles as List<Role>,
      action: action == const $CopyWithPlaceholder()
          ? _value.action
          // ignore: cast_nullable_to_non_nullable
          : action as String,
      resourceType: resourceType == const $CopyWithPlaceholder()
          ? _value.resourceType
          // ignore: cast_nullable_to_non_nullable
          : resourceType as String?,
      resourceId: resourceId == const $CopyWithPlaceholder()
          ? _value.resourceId
          // ignore: cast_nullable_to_non_nullable
          : resourceId as String?,
      caseId: caseId == const $CopyWithPlaceholder()
          ? _value.caseId
          // ignore: cast_nullable_to_non_nullable
          : caseId as String?,
      result: result == const $CopyWithPlaceholder()
          ? _value.result
          // ignore: cast_nullable_to_non_nullable
          : result as AuditEventResultEnum,
      reason: reason == const $CopyWithPlaceholder()
          ? _value.reason
          // ignore: cast_nullable_to_non_nullable
          : reason as String?,
      requestId: requestId == const $CopyWithPlaceholder()
          ? _value.requestId
          // ignore: cast_nullable_to_non_nullable
          : requestId as String?,
      at: at == const $CopyWithPlaceholder()
          ? _value.at
          // ignore: cast_nullable_to_non_nullable
          : at as DateTime,
      prevHash: prevHash == const $CopyWithPlaceholder()
          ? _value.prevHash
          // ignore: cast_nullable_to_non_nullable
          : prevHash as String,
      eventHash: eventHash == const $CopyWithPlaceholder()
          ? _value.eventHash
          // ignore: cast_nullable_to_non_nullable
          : eventHash as String,
    );
  }
}

extension $AuditEventCopyWith on AuditEvent {
  /// Returns a callable class that can be used as follows: `instanceOfAuditEvent.copyWith(...)` or like so:`instanceOfAuditEvent.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AuditEventCWProxy get copyWith => _$AuditEventCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AuditEvent _$AuditEventFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AuditEvent', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'seq',
          'id',
          'actorUserId',
          'actorOrg',
          'actorRoles',
          'action',
          'resourceType',
          'resourceId',
          'caseId',
          'result',
          'reason',
          'requestId',
          'at',
          'prevHash',
          'eventHash',
        ],
      );
      final val = AuditEvent(
        seq: $checkedConvert('seq', (v) => v as String),
        id: $checkedConvert('id', (v) => v as String),
        actorUserId: $checkedConvert('actorUserId', (v) => v as String?),
        actorOrg: $checkedConvert(
          'actorOrg',
          (v) => $enumDecodeNullable(_$OrgCodeEnumMap, v),
        ),
        actorRoles: $checkedConvert(
          'actorRoles',
          (v) => (v as List<dynamic>)
              .map((e) => $enumDecode(_$RoleEnumMap, e))
              .toList(),
        ),
        action: $checkedConvert('action', (v) => v as String),
        resourceType: $checkedConvert('resourceType', (v) => v as String?),
        resourceId: $checkedConvert('resourceId', (v) => v as String?),
        caseId: $checkedConvert('caseId', (v) => v as String?),
        result: $checkedConvert(
          'result',
          (v) => $enumDecode(_$AuditEventResultEnumEnumMap, v),
        ),
        reason: $checkedConvert('reason', (v) => v as String?),
        requestId: $checkedConvert('requestId', (v) => v as String?),
        at: $checkedConvert('at', (v) => DateTime.parse(v as String)),
        prevHash: $checkedConvert('prevHash', (v) => v as String),
        eventHash: $checkedConvert('eventHash', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$AuditEventToJson(AuditEvent instance) =>
    <String, dynamic>{
      'seq': instance.seq,
      'id': instance.id,
      'actorUserId': instance.actorUserId,
      'actorOrg': _$OrgCodeEnumMap[instance.actorOrg],
      'actorRoles': instance.actorRoles.map((e) => _$RoleEnumMap[e]!).toList(),
      'action': instance.action,
      'resourceType': instance.resourceType,
      'resourceId': instance.resourceId,
      'caseId': instance.caseId,
      'result': _$AuditEventResultEnumEnumMap[instance.result]!,
      'reason': instance.reason,
      'requestId': instance.requestId,
      'at': instance.at.toIso8601String(),
      'prevHash': instance.prevHash,
      'eventHash': instance.eventHash,
    };

const _$OrgCodeEnumMap = {
  OrgCode.POLICE: 'POLICE',
  OrgCode.FSL: 'FSL',
  OrgCode.COURT: 'COURT',
};

const _$RoleEnumMap = {
  Role.FIELD_OFFICER: 'FIELD_OFFICER',
  Role.INVESTIGATOR: 'INVESTIGATOR',
  Role.FORENSIC_ANALYST: 'FORENSIC_ANALYST',
  Role.SUPERVISOR: 'SUPERVISOR',
  Role.LEGAL_REVIEWER: 'LEGAL_REVIEWER',
  Role.SYSTEM_ADMIN: 'SYSTEM_ADMIN',
};

const _$AuditEventResultEnumEnumMap = {
  AuditEventResultEnum.ALLOW: 'ALLOW',
  AuditEventResultEnum.DENY: 'DENY',
  AuditEventResultEnum.ERROR: 'ERROR',
};
