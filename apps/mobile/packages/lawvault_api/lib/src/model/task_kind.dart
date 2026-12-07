//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// SEARCH_SEIZURE and SCENE_VISIT tasks are checked by the BNSS recording rules.
enum TaskKind {
  @JsonValue(r'GENERAL')
  GENERAL(r'GENERAL'),
  @JsonValue(r'SEARCH_SEIZURE')
  SEARCH_SEIZURE(r'SEARCH_SEIZURE'),
  @JsonValue(r'SCENE_VISIT')
  SCENE_VISIT(r'SCENE_VISIT');

  const TaskKind(this.value);

  final String value;

  @override
  String toString() => value;
}
