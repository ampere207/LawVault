//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// suggested: open links the model proposes (not Unrelated), most confident first; uncertain: \"Help the model\" — open pairs the model is least sure about (uncertainty sampling); reviewed: decided pairs.
enum CorrelationQueue {
  @JsonValue(r'suggested')
  suggested(r'suggested'),
  @JsonValue(r'uncertain')
  uncertain(r'uncertain'),
  @JsonValue(r'reviewed')
  reviewed(r'reviewed');

  const CorrelationQueue(this.value);

  final String value;

  @override
  String toString() => value;
}
