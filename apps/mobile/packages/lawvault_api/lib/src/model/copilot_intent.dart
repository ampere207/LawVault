//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

enum CopilotIntent {
  @JsonValue(r'BRIEFING')
  BRIEFING(r'BRIEFING'),
  @JsonValue(r'QA')
  QA(r'QA'),
  @JsonValue(r'EXPLAIN')
  EXPLAIN(r'EXPLAIN'),
  @JsonValue(r'PLAN')
  PLAN(r'PLAN'),
  @JsonValue(r'LEGAL')
  LEGAL(r'LEGAL'),
  @JsonValue(r'DRAFT')
  DRAFT(r'DRAFT'),
  @JsonValue(r'OUT_OF_SCOPE')
  OUT_OF_SCOPE(r'OUT_OF_SCOPE');

  const CopilotIntent(this.value);

  final String value;

  @override
  String toString() => value;
}
