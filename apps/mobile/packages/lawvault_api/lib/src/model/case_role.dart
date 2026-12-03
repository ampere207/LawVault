//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

enum CaseRole {
  @JsonValue(r'LEAD')
  LEAD(r'LEAD'),
  @JsonValue(r'MEMBER')
  MEMBER(r'MEMBER'),
  @JsonValue(r'ANALYST')
  ANALYST(r'ANALYST'),
  @JsonValue(r'REVIEWER')
  REVIEWER(r'REVIEWER');

  const CaseRole(this.value);

  final String value;

  @override
  String toString() => value;
}
