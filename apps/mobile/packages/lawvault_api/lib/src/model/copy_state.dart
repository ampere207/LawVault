//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// HEALTHY present and (last integrity scan) hash-matching · UNAVAILABLE backend did not answer (outage) · MISSING backend answered without the object · CORRUPT ciphertext SHA-256 differs from the recorded one.
enum CopyState {
  @JsonValue(r'HEALTHY')
  HEALTHY(r'HEALTHY'),
  @JsonValue(r'UNAVAILABLE')
  UNAVAILABLE(r'UNAVAILABLE'),
  @JsonValue(r'MISSING')
  MISSING(r'MISSING'),
  @JsonValue(r'CORRUPT')
  CORRUPT(r'CORRUPT');

  const CopyState(this.value);

  final String value;

  @override
  String toString() => value;
}
