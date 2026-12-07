//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'complete_task_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CompleteTaskRequest {
  /// Returns a new [CompleteTaskRequest] instance.
  CompleteTaskRequest({this.evidenceIds, this.note});

  /// Evidence collected for this task (same case). Captures that named the task are added.
  @JsonKey(name: r'evidenceIds', required: false, includeIfNull: false)
  final List<String>? evidenceIds;

  @JsonKey(name: r'note', required: false, includeIfNull: false)
  final String? note;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CompleteTaskRequest &&
          other.evidenceIds == evidenceIds &&
          other.note == note;

  @override
  int get hashCode => evidenceIds.hashCode + note.hashCode;

  factory CompleteTaskRequest.fromJson(Map<String, dynamic> json) =>
      _$CompleteTaskRequestFromJson(json);

  Map<String, dynamic> toJson() => _$CompleteTaskRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
