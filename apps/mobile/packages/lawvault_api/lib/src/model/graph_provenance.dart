//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// OBSERVED: a recorded fact (same hash, capture metadata). ALGORITHMIC: computed — a suggestion to check. HUMAN_CONFIRMED: reviewed and confirmed by an investigator.
enum GraphProvenance {
  @JsonValue(r'OBSERVED')
  OBSERVED(r'OBSERVED'),
  @JsonValue(r'ALGORITHMIC')
  ALGORITHMIC(r'ALGORITHMIC'),
  @JsonValue(r'HUMAN_CONFIRMED')
  HUMAN_CONFIRMED(r'HUMAN_CONFIRMED');

  const GraphProvenance(this.value);

  final String value;

  @override
  String toString() => value;
}
