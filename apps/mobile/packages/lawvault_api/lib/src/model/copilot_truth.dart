//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// FACT: states what a cited record says · INFERENCE: reasoning over cited records, marked as such · SUGGESTION: a proposal for the investigator (spec §19.4 truth levels).
enum CopilotTruth {
  @JsonValue(r'FACT')
  FACT(r'FACT'),
  @JsonValue(r'INFERENCE')
  INFERENCE(r'INFERENCE'),
  @JsonValue(r'SUGGESTION')
  SUGGESTION(r'SUGGESTION');

  const CopilotTruth(this.value);

  final String value;

  @override
  String toString() => value;
}
