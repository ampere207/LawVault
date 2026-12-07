//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

enum ApprovalKind {
  @JsonValue(r'TRANSFER')
  TRANSFER(r'TRANSFER'),
  @JsonValue(r'LEGAL_HOLD_SET')
  LEGAL_HOLD_SET(r'LEGAL_HOLD_SET'),
  @JsonValue(r'LEGAL_HOLD_RELEASE')
  LEGAL_HOLD_RELEASE(r'LEGAL_HOLD_RELEASE'),
  @JsonValue(r'DISPOSITION')
  DISPOSITION(r'DISPOSITION'),
  @JsonValue(r'SEALED_ACCESS')
  SEALED_ACCESS(r'SEALED_ACCESS');

  const ApprovalKind(this.value);

  final String value;

  @override
  String toString() => value;
}
