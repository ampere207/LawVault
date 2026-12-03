//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

enum CorrelationRelation {
  @JsonValue(r'DUPLICATE')
  DUPLICATE(r'DUPLICATE'),
  @JsonValue(r'RELATED')
  RELATED(r'RELATED'),
  @JsonValue(r'SUPPLEMENTARY')
  SUPPLEMENTARY(r'SUPPLEMENTARY'),
  @JsonValue(r'UNRELATED')
  UNRELATED(r'UNRELATED');

  const CorrelationRelation(this.value);

  final String value;

  @override
  String toString() => value;
}
