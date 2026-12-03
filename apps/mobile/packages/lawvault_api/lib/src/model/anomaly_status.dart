//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

enum AnomalyStatus {
  @JsonValue(r'OPEN')
  OPEN(r'OPEN'),
  @JsonValue(r'DISMISSED')
  DISMISSED(r'DISMISSED'),
  @JsonValue(r'ESCALATED')
  ESCALATED(r'ESCALATED'),
  @JsonValue(r'CONFIRMED')
  CONFIRMED(r'CONFIRMED');

  const AnomalyStatus(this.value);

  final String value;

  @override
  String toString() => value;
}
