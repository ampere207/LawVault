//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

enum TaskStatus {
  @JsonValue(r'OPEN')
  OPEN(r'OPEN'),
  @JsonValue(r'DONE')
  DONE(r'DONE'),
  @JsonValue(r'CANCELLED')
  CANCELLED(r'CANCELLED');

  const TaskStatus(this.value);

  final String value;

  @override
  String toString() => value;
}
