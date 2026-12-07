//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/task_can.dart';
import 'package:lawvault_api/src/model/task_status.dart';
import 'package:lawvault_api/src/model/approval_evidence.dart';
import 'package:lawvault_api/src/model/person_ref.dart';
import 'package:lawvault_api/src/model/task_kind.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'task.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Task {
  /// Returns a new [Task] instance.
  Task({
    required this.id,

    required this.caseId,

    required this.caseCode,

    required this.title,

    required this.kind,

    required this.instructions,

    required this.lat,

    required this.lon,

    required this.radiusM,

    required this.assignee,

    required this.dueAt,

    required this.overdue,

    required this.status,

    required this.evidence,

    required this.completionNote,

    required this.completedAt,

    required this.completedBy,

    required this.createdBy,

    required this.createdAt,

    required this.updatedAt,

    required this.can,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'caseId', required: true, includeIfNull: false)
  final String caseId;

  @JsonKey(name: r'caseCode', required: true, includeIfNull: false)
  final String caseCode;

  @JsonKey(name: r'title', required: true, includeIfNull: false)
  final String title;

  @JsonKey(name: r'kind', required: true, includeIfNull: false)
  final TaskKind kind;

  @JsonKey(name: r'instructions', required: true, includeIfNull: true)
  final String? instructions;

  @JsonKey(name: r'lat', required: true, includeIfNull: false)
  final num lat;

  @JsonKey(name: r'lon', required: true, includeIfNull: false)
  final num lon;

  @JsonKey(name: r'radiusM', required: true, includeIfNull: false)
  final int radiusM;

  @JsonKey(name: r'assignee', required: true, includeIfNull: true)
  final PersonRef? assignee;

  @JsonKey(name: r'dueAt', required: true, includeIfNull: true)
  final DateTime? dueAt;

  /// OPEN and past dueAt (derived on read).
  @JsonKey(name: r'overdue', required: true, includeIfNull: false)
  final bool overdue;

  @JsonKey(name: r'status', required: true, includeIfNull: false)
  final TaskStatus status;

  @JsonKey(name: r'evidence', required: true, includeIfNull: false)
  final List<ApprovalEvidence> evidence;

  @JsonKey(name: r'completionNote', required: true, includeIfNull: true)
  final String? completionNote;

  @JsonKey(name: r'completedAt', required: true, includeIfNull: true)
  final DateTime? completedAt;

  @JsonKey(name: r'completedBy', required: true, includeIfNull: true)
  final PersonRef? completedBy;

  @JsonKey(name: r'createdBy', required: true, includeIfNull: true)
  final PersonRef? createdBy;

  @JsonKey(name: r'createdAt', required: true, includeIfNull: false)
  final DateTime createdAt;

  @JsonKey(name: r'updatedAt', required: true, includeIfNull: false)
  final DateTime updatedAt;

  @JsonKey(name: r'can', required: true, includeIfNull: false)
  final TaskCan can;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Task &&
          other.id == id &&
          other.caseId == caseId &&
          other.caseCode == caseCode &&
          other.title == title &&
          other.kind == kind &&
          other.instructions == instructions &&
          other.lat == lat &&
          other.lon == lon &&
          other.radiusM == radiusM &&
          other.assignee == assignee &&
          other.dueAt == dueAt &&
          other.overdue == overdue &&
          other.status == status &&
          other.evidence == evidence &&
          other.completionNote == completionNote &&
          other.completedAt == completedAt &&
          other.completedBy == completedBy &&
          other.createdBy == createdBy &&
          other.createdAt == createdAt &&
          other.updatedAt == updatedAt &&
          other.can == can;

  @override
  int get hashCode =>
      id.hashCode +
      caseId.hashCode +
      caseCode.hashCode +
      title.hashCode +
      kind.hashCode +
      (instructions == null ? 0 : instructions.hashCode) +
      lat.hashCode +
      lon.hashCode +
      radiusM.hashCode +
      (assignee == null ? 0 : assignee.hashCode) +
      (dueAt == null ? 0 : dueAt.hashCode) +
      overdue.hashCode +
      status.hashCode +
      evidence.hashCode +
      (completionNote == null ? 0 : completionNote.hashCode) +
      (completedAt == null ? 0 : completedAt.hashCode) +
      (completedBy == null ? 0 : completedBy.hashCode) +
      (createdBy == null ? 0 : createdBy.hashCode) +
      createdAt.hashCode +
      updatedAt.hashCode +
      can.hashCode;

  factory Task.fromJson(Map<String, dynamic> json) => _$TaskFromJson(json);

  Map<String, dynamic> toJson() => _$TaskToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
