//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

enum IntegrityState {
  @JsonValue(r'VERIFIED')
  VERIFIED(r'VERIFIED'),
  @JsonValue(r'UNVERIFIED')
  UNVERIFIED(r'UNVERIFIED'),
  @JsonValue(r'MISMATCH')
  MISMATCH(r'MISMATCH'),
  @JsonValue(r'UNAVAILABLE')
  UNAVAILABLE(r'UNAVAILABLE');

  const IntegrityState(this.value);

  final String value;

  @override
  String toString() => value;
}
