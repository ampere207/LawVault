//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

enum AlertSeverity {
  @JsonValue(r'INFO')
  INFO(r'INFO'),
  @JsonValue(r'WARN')
  WARN(r'WARN'),
  @JsonValue(r'HIGH')
  HIGH(r'HIGH'),
  @JsonValue(r'CRITICAL')
  CRITICAL(r'CRITICAL');

  const AlertSeverity(this.value);

  final String value;

  @override
  String toString() => value;
}
