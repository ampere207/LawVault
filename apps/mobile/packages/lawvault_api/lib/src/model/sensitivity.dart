//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

enum Sensitivity {
  @JsonValue(r'NORMAL')
  NORMAL(r'NORMAL'),
  @JsonValue(r'RESTRICTED')
  RESTRICTED(r'RESTRICTED'),
  @JsonValue(r'SEALED')
  SEALED(r'SEALED');

  const Sensitivity(this.value);

  final String value;

  @override
  String toString() => value;
}
