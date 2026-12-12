//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

enum AlertKind {
  @JsonValue(r'INSIDER_SCORE')
  INSIDER_SCORE(r'INSIDER_SCORE'),
  @JsonValue(r'DENY_BURST')
  DENY_BURST(r'DENY_BURST'),
  @JsonValue(r'INTEGRITY_MISMATCH')
  INTEGRITY_MISMATCH(r'INTEGRITY_MISMATCH'),
  @JsonValue(r'OBJECT_MISSING')
  OBJECT_MISSING(r'OBJECT_MISSING'),
  @JsonValue(r'STORAGE_UNAVAILABLE')
  STORAGE_UNAVAILABLE(r'STORAGE_UNAVAILABLE'),
  @JsonValue(r'APPROVAL_PENDING')
  APPROVAL_PENDING(r'APPROVAL_PENDING'),
  @JsonValue(r'TRANSFER_NOT_ACCEPTED')
  TRANSFER_NOT_ACCEPTED(r'TRANSFER_NOT_ACCEPTED'),
  @JsonValue(r'ANCHOR_FAILED')
  ANCHOR_FAILED(r'ANCHOR_FAILED'),
  @JsonValue(r'LEDGER_DIVERGENCE')
  LEDGER_DIVERGENCE(r'LEDGER_DIVERGENCE'),
  @JsonValue(r'MALWARE_DETECTED')
  MALWARE_DETECTED(r'MALWARE_DETECTED');

  const AlertKind(this.value);

  final String value;

  @override
  String toString() => value;
}
