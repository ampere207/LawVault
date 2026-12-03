//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

enum CaseStatus {
  @JsonValue(r'OPEN')
  OPEN(r'OPEN'),
  @JsonValue(r'UNDER_INVESTIGATION')
  UNDER_INVESTIGATION(r'UNDER_INVESTIGATION'),
  @JsonValue(r'CHARGESHEETED')
  CHARGESHEETED(r'CHARGESHEETED'),
  @JsonValue(r'CLOSED')
  CLOSED(r'CLOSED'),
  @JsonValue(r'ARCHIVED')
  ARCHIVED(r'ARCHIVED');

  const CaseStatus(this.value);

  final String value;

  @override
  String toString() => value;
}
