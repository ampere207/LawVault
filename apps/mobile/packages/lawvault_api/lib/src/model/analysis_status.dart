//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// SKIPPED_UNSUPPORTED: the format has no pipeline yet; recorded, never silently ignored.
enum AnalysisStatus {
  @JsonValue(r'QUEUED')
  QUEUED(r'QUEUED'),
  @JsonValue(r'RUNNING')
  RUNNING(r'RUNNING'),
  @JsonValue(r'SUCCEEDED')
  SUCCEEDED(r'SUCCEEDED'),
  @JsonValue(r'FAILED')
  FAILED(r'FAILED'),
  @JsonValue(r'SKIPPED_UNSUPPORTED')
  SKIPPED_UNSUPPORTED(r'SKIPPED_UNSUPPORTED');

  const AnalysisStatus(this.value);

  final String value;

  @override
  String toString() => value;
}
