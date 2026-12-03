//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

enum SuggestionStatus {
  @JsonValue(r'SUGGESTED')
  SUGGESTED(r'SUGGESTED'),
  @JsonValue(r'CONFIRMED')
  CONFIRMED(r'CONFIRMED'),
  @JsonValue(r'REJECTED')
  REJECTED(r'REJECTED'),
  @JsonValue(r'INCONCLUSIVE')
  INCONCLUSIVE(r'INCONCLUSIVE');

  const SuggestionStatus(this.value);

  final String value;

  @override
  String toString() => value;
}
