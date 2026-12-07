//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'task_can.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class TaskCan {
  /// Returns a new [TaskCan] instance.
  TaskCan({required this.manage, required this.complete});

  @JsonKey(name: r'manage', required: true, includeIfNull: false)
  final bool manage;

  @JsonKey(name: r'complete', required: true, includeIfNull: false)
  final bool complete;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TaskCan && other.manage == manage && other.complete == complete;

  @override
  int get hashCode => manage.hashCode + complete.hashCode;

  factory TaskCan.fromJson(Map<String, dynamic> json) =>
      _$TaskCanFromJson(json);

  Map<String, dynamic> toJson() => _$TaskCanToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
