// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'alert.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AlertCWProxy {
  Alert id(String id);

  Alert severity(AlertSeverity severity);

  Alert kind(AlertKind kind);

  Alert message(String message);

  Alert caseId(String? caseId);

  Alert evidenceId(String? evidenceId);

  Alert evidenceCode(String? evidenceCode);

  Alert subject(AlertSubject? subject);

  Alert anomaly(Anomaly? anomaly);

  Alert details(Map<String, Object?> details);

  Alert createdAt(DateTime createdAt);

  Alert ackAt(DateTime? ackAt);

  Alert ackBy(String? ackBy);

  Alert ackNote(String? ackNote);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Alert(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Alert(...).copyWith(id: 12, name: "My name")
  /// ````
  Alert call({
    String id,
    AlertSeverity severity,
    AlertKind kind,
    String message,
    String? caseId,
    String? evidenceId,
    String? evidenceCode,
    AlertSubject? subject,
    Anomaly? anomaly,
    Map<String, Object?> details,
    DateTime createdAt,
    DateTime? ackAt,
    String? ackBy,
    String? ackNote,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfAlert.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfAlert.copyWith.fieldName(...)`
class _$AlertCWProxyImpl implements _$AlertCWProxy {
  const _$AlertCWProxyImpl(this._value);

  final Alert _value;

  @override
  Alert id(String id) => this(id: id);

  @override
  Alert severity(AlertSeverity severity) => this(severity: severity);

  @override
  Alert kind(AlertKind kind) => this(kind: kind);

  @override
  Alert message(String message) => this(message: message);

  @override
  Alert caseId(String? caseId) => this(caseId: caseId);

  @override
  Alert evidenceId(String? evidenceId) => this(evidenceId: evidenceId);

  @override
  Alert evidenceCode(String? evidenceCode) => this(evidenceCode: evidenceCode);

  @override
  Alert subject(AlertSubject? subject) => this(subject: subject);

  @override
  Alert anomaly(Anomaly? anomaly) => this(anomaly: anomaly);

  @override
  Alert details(Map<String, Object?> details) => this(details: details);

  @override
  Alert createdAt(DateTime createdAt) => this(createdAt: createdAt);

  @override
  Alert ackAt(DateTime? ackAt) => this(ackAt: ackAt);

  @override
  Alert ackBy(String? ackBy) => this(ackBy: ackBy);

  @override
  Alert ackNote(String? ackNote) => this(ackNote: ackNote);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Alert(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Alert(...).copyWith(id: 12, name: "My name")
  /// ````
  Alert call({
    Object? id = const $CopyWithPlaceholder(),
    Object? severity = const $CopyWithPlaceholder(),
    Object? kind = const $CopyWithPlaceholder(),
    Object? message = const $CopyWithPlaceholder(),
    Object? caseId = const $CopyWithPlaceholder(),
    Object? evidenceId = const $CopyWithPlaceholder(),
    Object? evidenceCode = const $CopyWithPlaceholder(),
    Object? subject = const $CopyWithPlaceholder(),
    Object? anomaly = const $CopyWithPlaceholder(),
    Object? details = const $CopyWithPlaceholder(),
    Object? createdAt = const $CopyWithPlaceholder(),
    Object? ackAt = const $CopyWithPlaceholder(),
    Object? ackBy = const $CopyWithPlaceholder(),
    Object? ackNote = const $CopyWithPlaceholder(),
  }) {
    return Alert(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      severity: severity == const $CopyWithPlaceholder()
          ? _value.severity
          // ignore: cast_nullable_to_non_nullable
          : severity as AlertSeverity,
      kind: kind == const $CopyWithPlaceholder()
          ? _value.kind
          // ignore: cast_nullable_to_non_nullable
          : kind as AlertKind,
      message: message == const $CopyWithPlaceholder()
          ? _value.message
          // ignore: cast_nullable_to_non_nullable
          : message as String,
      caseId: caseId == const $CopyWithPlaceholder()
          ? _value.caseId
          // ignore: cast_nullable_to_non_nullable
          : caseId as String?,
      evidenceId: evidenceId == const $CopyWithPlaceholder()
          ? _value.evidenceId
          // ignore: cast_nullable_to_non_nullable
          : evidenceId as String?,
      evidenceCode: evidenceCode == const $CopyWithPlaceholder()
          ? _value.evidenceCode
          // ignore: cast_nullable_to_non_nullable
          : evidenceCode as String?,
      subject: subject == const $CopyWithPlaceholder()
          ? _value.subject
          // ignore: cast_nullable_to_non_nullable
          : subject as AlertSubject?,
      anomaly: anomaly == const $CopyWithPlaceholder()
          ? _value.anomaly
          // ignore: cast_nullable_to_non_nullable
          : anomaly as Anomaly?,
      details: details == const $CopyWithPlaceholder()
          ? _value.details
          // ignore: cast_nullable_to_non_nullable
          : details as Map<String, Object?>,
      createdAt: createdAt == const $CopyWithPlaceholder()
          ? _value.createdAt
          // ignore: cast_nullable_to_non_nullable
          : createdAt as DateTime,
      ackAt: ackAt == const $CopyWithPlaceholder()
          ? _value.ackAt
          // ignore: cast_nullable_to_non_nullable
          : ackAt as DateTime?,
      ackBy: ackBy == const $CopyWithPlaceholder()
          ? _value.ackBy
          // ignore: cast_nullable_to_non_nullable
          : ackBy as String?,
      ackNote: ackNote == const $CopyWithPlaceholder()
          ? _value.ackNote
          // ignore: cast_nullable_to_non_nullable
          : ackNote as String?,
    );
  }
}

extension $AlertCopyWith on Alert {
  /// Returns a callable class that can be used as follows: `instanceOfAlert.copyWith(...)` or like so:`instanceOfAlert.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AlertCWProxy get copyWith => _$AlertCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Alert _$AlertFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('Alert', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'severity',
      'kind',
      'message',
      'caseId',
      'evidenceId',
      'evidenceCode',
      'subject',
      'anomaly',
      'details',
      'createdAt',
      'ackAt',
      'ackBy',
      'ackNote',
    ],
  );
  final val = Alert(
    id: $checkedConvert('id', (v) => v as String),
    severity: $checkedConvert(
      'severity',
      (v) => $enumDecode(_$AlertSeverityEnumMap, v),
    ),
    kind: $checkedConvert('kind', (v) => $enumDecode(_$AlertKindEnumMap, v)),
    message: $checkedConvert('message', (v) => v as String),
    caseId: $checkedConvert('caseId', (v) => v as String?),
    evidenceId: $checkedConvert('evidenceId', (v) => v as String?),
    evidenceCode: $checkedConvert('evidenceCode', (v) => v as String?),
    subject: $checkedConvert(
      'subject',
      (v) =>
          v == null ? null : AlertSubject.fromJson(v as Map<String, dynamic>),
    ),
    anomaly: $checkedConvert(
      'anomaly',
      (v) => v == null ? null : Anomaly.fromJson(v as Map<String, dynamic>),
    ),
    details: $checkedConvert('details', (v) => v as Map<String, dynamic>),
    createdAt: $checkedConvert('createdAt', (v) => DateTime.parse(v as String)),
    ackAt: $checkedConvert(
      'ackAt',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    ackBy: $checkedConvert('ackBy', (v) => v as String?),
    ackNote: $checkedConvert('ackNote', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$AlertToJson(Alert instance) => <String, dynamic>{
  'id': instance.id,
  'severity': _$AlertSeverityEnumMap[instance.severity]!,
  'kind': _$AlertKindEnumMap[instance.kind]!,
  'message': instance.message,
  'caseId': instance.caseId,
  'evidenceId': instance.evidenceId,
  'evidenceCode': instance.evidenceCode,
  'subject': instance.subject?.toJson(),
  'anomaly': instance.anomaly?.toJson(),
  'details': instance.details,
  'createdAt': instance.createdAt.toIso8601String(),
  'ackAt': instance.ackAt?.toIso8601String(),
  'ackBy': instance.ackBy,
  'ackNote': instance.ackNote,
};

const _$AlertSeverityEnumMap = {
  AlertSeverity.INFO: 'INFO',
  AlertSeverity.WARN: 'WARN',
  AlertSeverity.HIGH: 'HIGH',
  AlertSeverity.CRITICAL: 'CRITICAL',
};

const _$AlertKindEnumMap = {
  AlertKind.INSIDER_SCORE: 'INSIDER_SCORE',
  AlertKind.DENY_BURST: 'DENY_BURST',
  AlertKind.INTEGRITY_MISMATCH: 'INTEGRITY_MISMATCH',
  AlertKind.OBJECT_MISSING: 'OBJECT_MISSING',
  AlertKind.STORAGE_UNAVAILABLE: 'STORAGE_UNAVAILABLE',
  AlertKind.APPROVAL_PENDING: 'APPROVAL_PENDING',
  AlertKind.TRANSFER_NOT_ACCEPTED: 'TRANSFER_NOT_ACCEPTED',
  AlertKind.ANCHOR_FAILED: 'ANCHOR_FAILED',
  AlertKind.LEDGER_DIVERGENCE: 'LEDGER_DIVERGENCE',
  AlertKind.MALWARE_DETECTED: 'MALWARE_DETECTED',
};
