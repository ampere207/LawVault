//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// EXPIRED is derived: an unused request past expiresAt.
enum ApprovalStatus {
  @JsonValue(r'PENDING')
  PENDING(r'PENDING'),
  @JsonValue(r'APPROVED')
  APPROVED(r'APPROVED'),
  @JsonValue(r'REJECTED')
  REJECTED(r'REJECTED'),
  @JsonValue(r'CANCELLED')
  CANCELLED(r'CANCELLED'),
  @JsonValue(r'EXECUTED')
  EXECUTED(r'EXECUTED'),
  @JsonValue(r'EXPIRED')
  EXPIRED(r'EXPIRED');

  const ApprovalStatus(this.value);

  final String value;

  @override
  String toString() => value;
}
