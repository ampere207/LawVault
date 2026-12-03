//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

enum EvidenceStatus {
  @JsonValue(r'RECEIVED')
  RECEIVED(r'RECEIVED'),
  @JsonValue(r'VERIFYING')
  VERIFYING(r'VERIFYING'),
  @JsonValue(r'REGISTERED')
  REGISTERED(r'REGISTERED'),
  @JsonValue(r'REJECTED')
  REJECTED(r'REJECTED'),
  @JsonValue(r'IN_CUSTODY')
  IN_CUSTODY(r'IN_CUSTODY'),
  @JsonValue(r'TRANSFER_PENDING')
  TRANSFER_PENDING(r'TRANSFER_PENDING'),
  @JsonValue(r'UNDER_EXAMINATION')
  UNDER_EXAMINATION(r'UNDER_EXAMINATION'),
  @JsonValue(r'SUBMITTED_TO_COURT')
  SUBMITTED_TO_COURT(r'SUBMITTED_TO_COURT'),
  @JsonValue(r'DISPOSAL_PENDING')
  DISPOSAL_PENDING(r'DISPOSAL_PENDING'),
  @JsonValue(r'DISPOSED')
  DISPOSED(r'DISPOSED');

  const EvidenceStatus(this.value);

  final String value;

  @override
  String toString() => value;
}
