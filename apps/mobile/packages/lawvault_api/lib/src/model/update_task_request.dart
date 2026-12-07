//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/task_kind.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'update_task_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class UpdateTaskRequest {
  /// Returns a new [UpdateTaskRequest] instance.
  UpdateTaskRequest({
    this.title,

    this.kind,

    this.instructions,

    this.lat,

    this.lon,

    this.radiusM,

    this.assigneeId,

    this.dueAt,

    this.status,
  });

  @JsonKey(name: r'title', required: false, includeIfNull: false)
  final String? title;

  @JsonKey(name: r'kind', required: false, includeIfNull: false)
  final TaskKind? kind;

  @JsonKey(name: r'instructions', required: false, includeIfNull: false)
  final String? instructions;

  // minimum: -90
  // maximum: 90
  @JsonKey(name: r'lat', required: false, includeIfNull: false)
  final num? lat;

  // minimum: -180
  // maximum: 180
  @JsonKey(name: r'lon', required: false, includeIfNull: false)
  final num? lon;

  // minimum: 5
  // maximum: 50000
  @JsonKey(name: r'radiusM', required: false, includeIfNull: false)
  final int? radiusM;

  @JsonKey(name: r'assigneeId', required: false, includeIfNull: false)
  final String? assigneeId;

  @JsonKey(name: r'dueAt', required: false, includeIfNull: false)
  final DateTime? dueAt;

  /// Cancel, or reopen a cancelled task. DONE is set by completing.
  @JsonKey(name: r'status', required: false, includeIfNull: false)
  final UpdateTaskRequestStatusEnum? status;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UpdateTaskRequest &&
          other.title == title &&
          other.kind == kind &&
          other.instructions == instructions &&
          other.lat == lat &&
          other.lon == lon &&
          other.radiusM == radiusM &&
          other.assigneeId == assigneeId &&
          other.dueAt == dueAt &&
          other.status == status;

  @override
  int get hashCode =>
      title.hashCode +
      kind.hashCode +
      (instructions == null ? 0 : instructions.hashCode) +
      lat.hashCode +
      lon.hashCode +
      radiusM.hashCode +
      (assigneeId == null ? 0 : assigneeId.hashCode) +
      (dueAt == null ? 0 : dueAt.hashCode) +
      status.hashCode;

  factory UpdateTaskRequest.fromJson(Map<String, dynamic> json) =>
      _$UpdateTaskRequestFromJson(json);

  Map<String, dynamic> toJson() => _$UpdateTaskRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

/// Cancel, or reopen a cancelled task. DONE is set by completing.
enum UpdateTaskRequestStatusEnum {
  @JsonValue(r'OPEN')
  OPEN(r'OPEN'),
  @JsonValue(r'CANCELLED')
  CANCELLED(r'CANCELLED');

  const UpdateTaskRequestStatusEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
