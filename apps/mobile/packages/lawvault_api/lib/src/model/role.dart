//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

enum Role {
  @JsonValue(r'FIELD_OFFICER')
  FIELD_OFFICER(r'FIELD_OFFICER'),
  @JsonValue(r'INVESTIGATOR')
  INVESTIGATOR(r'INVESTIGATOR'),
  @JsonValue(r'FORENSIC_ANALYST')
  FORENSIC_ANALYST(r'FORENSIC_ANALYST'),
  @JsonValue(r'SUPERVISOR')
  SUPERVISOR(r'SUPERVISOR'),
  @JsonValue(r'LEGAL_REVIEWER')
  LEGAL_REVIEWER(r'LEGAL_REVIEWER'),
  @JsonValue(r'SYSTEM_ADMIN')
  SYSTEM_ADMIN(r'SYSTEM_ADMIN');

  const Role(this.value);

  final String value;

  @override
  String toString() => value;
}
