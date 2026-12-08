//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// PENDING built · SUBMITTED chain tx sent · CONFIRMED enough confirmations (or OTS calendar receipt) · RECORDING / RECORDED the anchor record on the LawVault ledger · FAILED needs a person.
enum AnchorStatus {
  @JsonValue(r'PENDING')
  PENDING(r'PENDING'),
  @JsonValue(r'SUBMITTED')
  SUBMITTED(r'SUBMITTED'),
  @JsonValue(r'CONFIRMED')
  CONFIRMED(r'CONFIRMED'),
  @JsonValue(r'RECORDING')
  RECORDING(r'RECORDING'),
  @JsonValue(r'RECORDED')
  RECORDED(r'RECORDED'),
  @JsonValue(r'FAILED')
  FAILED(r'FAILED');

  const AnchorStatus(this.value);

  final String value;

  @override
  String toString() => value;
}
