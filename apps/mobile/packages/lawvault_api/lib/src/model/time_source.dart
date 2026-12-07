//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

enum TimeSource {
  @JsonValue(r'DEVICE')
  DEVICE(r'DEVICE'),
  @JsonValue(r'SERVER')
  SERVER(r'SERVER'),
  @JsonValue(r'TSA')
  TSA(r'TSA'),
  @JsonValue(r'LEDGER')
  LEDGER(r'LEDGER'),
  @JsonValue(r'EXIF')
  EXIF(r'EXIF'),
  @JsonValue(r'MANUAL')
  MANUAL(r'MANUAL'),
  @JsonValue(r'EXTERNAL')
  EXTERNAL(r'EXTERNAL');

  const TimeSource(this.value);

  final String value;

  @override
  String toString() => value;
}
