//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

enum KeySecurityLevel {
  @JsonValue(r'STRONGBOX')
  STRONGBOX(r'STRONGBOX'),
  @JsonValue(r'TEE')
  TEE(r'TEE'),
  @JsonValue(r'SECURE_ENCLAVE')
  SECURE_ENCLAVE(r'SECURE_ENCLAVE'),
  @JsonValue(r'SOFTWARE')
  SOFTWARE(r'SOFTWARE');

  const KeySecurityLevel(this.value);

  final String value;

  @override
  String toString() => value;
}
