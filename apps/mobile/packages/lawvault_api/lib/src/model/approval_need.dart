//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// NONE: no approval needed. REQUIRED: request one first. REQUESTED: waiting for a decision. APPROVED: an approved request will be used.
enum ApprovalNeed {
  @JsonValue(r'NONE')
  NONE(r'NONE'),
  @JsonValue(r'REQUIRED')
  REQUIRED(r'REQUIRED'),
  @JsonValue(r'REQUESTED')
  REQUESTED(r'REQUESTED'),
  @JsonValue(r'APPROVED')
  APPROVED(r'APPROVED');

  const ApprovalNeed(this.value);

  final String value;

  @override
  String toString() => value;
}
