//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

enum AnomalyKind {
  @JsonValue(r'ELA_SUSPECT')
  ELA_SUSPECT(r'ELA_SUSPECT'),
  @JsonValue(r'METADATA_INCONSISTENT')
  METADATA_INCONSISTENT(r'METADATA_INCONSISTENT'),
  @JsonValue(r'DEEPFAKE_SUSPECT')
  DEEPFAKE_SUSPECT(r'DEEPFAKE_SUSPECT'),
  @JsonValue(r'FORMAT_CHANGE')
  FORMAT_CHANGE(r'FORMAT_CHANGE'),
  @JsonValue(r'LOCATION_TIME_CONFLICT')
  LOCATION_TIME_CONFLICT(r'LOCATION_TIME_CONFLICT'),
  @JsonValue(r'INSIDER_ACCESS')
  INSIDER_ACCESS(r'INSIDER_ACCESS');

  const AnomalyKind(this.value);

  final String value;

  @override
  String toString() => value;
}
