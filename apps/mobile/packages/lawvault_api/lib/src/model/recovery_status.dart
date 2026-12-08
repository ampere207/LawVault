//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

enum RecoveryStatus {
  @JsonValue(r'PENDING')
  PENDING(r'PENDING'),
  @JsonValue(r'EXECUTED')
  EXECUTED(r'EXECUTED'),
  @JsonValue(r'FAILED')
  FAILED(r'FAILED'),
  @JsonValue(r'REJECTED')
  REJECTED(r'REJECTED');

  const RecoveryStatus(this.value);

  final String value;

  @override
  String toString() => value;
}
