//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/anomaly.dart';
import 'package:lawvault_api/src/model/alert_kind.dart';
import 'package:lawvault_api/src/model/alert_subject.dart';
import 'package:lawvault_api/src/model/alert_severity.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'alert.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Alert {
  /// Returns a new [Alert] instance.
  Alert({
    required this.id,

    required this.severity,

    required this.kind,

    required this.message,

    required this.caseId,

    required this.evidenceId,

    required this.evidenceCode,

    required this.subject,

    required this.anomaly,

    required this.details,

    required this.createdAt,

    required this.ackAt,

    required this.ackBy,

    required this.ackNote,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'severity', required: true, includeIfNull: false)
  final AlertSeverity severity;

  @JsonKey(name: r'kind', required: true, includeIfNull: false)
  final AlertKind kind;

  /// Plain, content-free wording: ids, codes and counts only.
  @JsonKey(name: r'message', required: true, includeIfNull: false)
  final String message;

  @JsonKey(name: r'caseId', required: true, includeIfNull: true)
  final String? caseId;

  @JsonKey(name: r'evidenceId', required: true, includeIfNull: true)
  final String? evidenceId;

  @JsonKey(name: r'evidenceCode', required: true, includeIfNull: true)
  final String? evidenceCode;

  @JsonKey(name: r'subject', required: true, includeIfNull: true)
  final AlertSubject? subject;

  /// INSIDER_SCORE: the flag with its features and reasons, for supervisor review.
  @JsonKey(name: r'anomaly', required: true, includeIfNull: true)
  final Anomaly? anomaly;

  @JsonKey(name: r'details', required: true, includeIfNull: false)
  final Map<String, Object?> details;

  @JsonKey(name: r'createdAt', required: true, includeIfNull: false)
  final DateTime createdAt;

  @JsonKey(name: r'ackAt', required: true, includeIfNull: true)
  final DateTime? ackAt;

  @JsonKey(name: r'ackBy', required: true, includeIfNull: true)
  final String? ackBy;

  @JsonKey(name: r'ackNote', required: true, includeIfNull: true)
  final String? ackNote;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Alert &&
          other.id == id &&
          other.severity == severity &&
          other.kind == kind &&
          other.message == message &&
          other.caseId == caseId &&
          other.evidenceId == evidenceId &&
          other.evidenceCode == evidenceCode &&
          other.subject == subject &&
          other.anomaly == anomaly &&
          other.details == details &&
          other.createdAt == createdAt &&
          other.ackAt == ackAt &&
          other.ackBy == ackBy &&
          other.ackNote == ackNote;

  @override
  int get hashCode =>
      id.hashCode +
      severity.hashCode +
      kind.hashCode +
      message.hashCode +
      (caseId == null ? 0 : caseId.hashCode) +
      (evidenceId == null ? 0 : evidenceId.hashCode) +
      (evidenceCode == null ? 0 : evidenceCode.hashCode) +
      (subject == null ? 0 : subject.hashCode) +
      (anomaly == null ? 0 : anomaly.hashCode) +
      details.hashCode +
      createdAt.hashCode +
      (ackAt == null ? 0 : ackAt.hashCode) +
      (ackBy == null ? 0 : ackBy.hashCode) +
      (ackNote == null ? 0 : ackNote.hashCode);

  factory Alert.fromJson(Map<String, dynamic> json) => _$AlertFromJson(json);

  Map<String, dynamic> toJson() => _$AlertToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
