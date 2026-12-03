//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// PENDING_LEDGER: saved, waiting for the ledger registry; captures are accepted once ACTIVE.
enum DeviceStatus {
  @JsonValue(r'PENDING_LEDGER')
  PENDING_LEDGER(r'PENDING_LEDGER'),
  @JsonValue(r'ACTIVE')
  ACTIVE(r'ACTIVE'),
  @JsonValue(r'REVOKED')
  REVOKED(r'REVOKED');

  const DeviceStatus(this.value);

  final String value;

  @override
  String toString() => value;
}
