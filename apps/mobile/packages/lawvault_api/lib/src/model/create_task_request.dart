//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/task_kind.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'create_task_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CreateTaskRequest {
  /// Returns a new [CreateTaskRequest] instance.
  CreateTaskRequest({
    required this.title,

    this.kind = TaskKind.GENERAL,

    this.instructions,

    required this.lat,

    required this.lon,

    this.radiusM = 100,

    this.assigneeId,

    this.dueAt,
  });

  @JsonKey(name: r'title', required: true, includeIfNull: false)
  final String title;

  @JsonKey(
    defaultValue: TaskKind.GENERAL,
    name: r'kind',
    required: false,
    includeIfNull: false,
  )
  final TaskKind? kind;

  @JsonKey(name: r'instructions', required: false, includeIfNull: false)
  final String? instructions;

  // minimum: -90
  // maximum: 90
  @JsonKey(name: r'lat', required: true, includeIfNull: false)
  final num lat;

  // minimum: -180
  // maximum: 180
  @JsonKey(name: r'lon', required: true, includeIfNull: false)
  final num lon;

  // minimum: 5
  // maximum: 50000
  @JsonKey(
    defaultValue: 100,
    name: r'radiusM',
    required: false,
    includeIfNull: false,
  )
  final int? radiusM;

  /// An active member of the case.
  @JsonKey(name: r'assigneeId', required: false, includeIfNull: false)
  final String? assigneeId;

  @JsonKey(name: r'dueAt', required: false, includeIfNull: false)
  final DateTime? dueAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CreateTaskRequest &&
          other.title == title &&
          other.kind == kind &&
          other.instructions == instructions &&
          other.lat == lat &&
          other.lon == lon &&
          other.radiusM == radiusM &&
          other.assigneeId == assigneeId &&
          other.dueAt == dueAt;

  @override
  int get hashCode =>
      title.hashCode +
      kind.hashCode +
      instructions.hashCode +
      lat.hashCode +
      lon.hashCode +
      radiusM.hashCode +
      assigneeId.hashCode +
      dueAt.hashCode;

  factory CreateTaskRequest.fromJson(Map<String, dynamic> json) =>
      _$CreateTaskRequestFromJson(json);

  Map<String, dynamic> toJson() => _$CreateTaskRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
