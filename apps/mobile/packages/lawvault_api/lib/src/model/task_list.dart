//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/task.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'task_list.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class TaskList {
  /// Returns a new [TaskList] instance.
  TaskList({required this.items, required this.canManage});

  @JsonKey(name: r'items', required: true, includeIfNull: false)
  final List<Task> items;

  @JsonKey(name: r'canManage', required: true, includeIfNull: false)
  final bool canManage;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TaskList && other.items == items && other.canManage == canManage;

  @override
  int get hashCode => items.hashCode + canManage.hashCode;

  factory TaskList.fromJson(Map<String, dynamic> json) =>
      _$TaskListFromJson(json);

  Map<String, dynamic> toJson() => _$TaskListToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
