//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/role.dart';
import 'package:lawvault_api/src/model/org_code.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'audit_event.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AuditEvent {
  /// Returns a new [AuditEvent] instance.
  AuditEvent({
    required this.seq,

    required this.id,

    required this.actorUserId,

    required this.actorOrg,

    required this.actorRoles,

    required this.action,

    required this.resourceType,

    required this.resourceId,

    required this.caseId,

    required this.result,

    required this.reason,

    required this.requestId,

    required this.at,

    required this.prevHash,

    required this.eventHash,
  });

  @JsonKey(name: r'seq', required: true, includeIfNull: false)
  final String seq;

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'actorUserId', required: true, includeIfNull: true)
  final String? actorUserId;

  @JsonKey(name: r'actorOrg', required: true, includeIfNull: true)
  final OrgCode? actorOrg;

  @JsonKey(name: r'actorRoles', required: true, includeIfNull: false)
  final List<Role> actorRoles;

  @JsonKey(name: r'action', required: true, includeIfNull: false)
  final String action;

  @JsonKey(name: r'resourceType', required: true, includeIfNull: true)
  final String? resourceType;

  @JsonKey(name: r'resourceId', required: true, includeIfNull: true)
  final String? resourceId;

  @JsonKey(name: r'caseId', required: true, includeIfNull: true)
  final String? caseId;

  @JsonKey(name: r'result', required: true, includeIfNull: false)
  final AuditEventResultEnum result;

  @JsonKey(name: r'reason', required: true, includeIfNull: true)
  final String? reason;

  @JsonKey(name: r'requestId', required: true, includeIfNull: true)
  final String? requestId;

  @JsonKey(name: r'at', required: true, includeIfNull: false)
  final DateTime at;

  @JsonKey(name: r'prevHash', required: true, includeIfNull: false)
  final String prevHash;

  @JsonKey(name: r'eventHash', required: true, includeIfNull: false)
  final String eventHash;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AuditEvent &&
          other.seq == seq &&
          other.id == id &&
          other.actorUserId == actorUserId &&
          other.actorOrg == actorOrg &&
          other.actorRoles == actorRoles &&
          other.action == action &&
          other.resourceType == resourceType &&
          other.resourceId == resourceId &&
          other.caseId == caseId &&
          other.result == result &&
          other.reason == reason &&
          other.requestId == requestId &&
          other.at == at &&
          other.prevHash == prevHash &&
          other.eventHash == eventHash;

  @override
  int get hashCode =>
      seq.hashCode +
      id.hashCode +
      (actorUserId == null ? 0 : actorUserId.hashCode) +
      (actorOrg == null ? 0 : actorOrg.hashCode) +
      actorRoles.hashCode +
      action.hashCode +
      (resourceType == null ? 0 : resourceType.hashCode) +
      (resourceId == null ? 0 : resourceId.hashCode) +
      (caseId == null ? 0 : caseId.hashCode) +
      result.hashCode +
      (reason == null ? 0 : reason.hashCode) +
      (requestId == null ? 0 : requestId.hashCode) +
      at.hashCode +
      prevHash.hashCode +
      eventHash.hashCode;

  factory AuditEvent.fromJson(Map<String, dynamic> json) =>
      _$AuditEventFromJson(json);

  Map<String, dynamic> toJson() => _$AuditEventToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum AuditEventResultEnum {
  @JsonValue(r'ALLOW')
  ALLOW(r'ALLOW'),
  @JsonValue(r'DENY')
  DENY(r'DENY'),
  @JsonValue(r'ERROR')
  ERROR(r'ERROR');

  const AuditEventResultEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
