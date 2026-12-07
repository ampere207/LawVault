//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

enum LocationSource {
  @JsonValue(r'GPS')
  GPS(r'GPS'),
  @JsonValue(r'NETWORK')
  NETWORK(r'NETWORK'),
  @JsonValue(r'MANUAL')
  MANUAL(r'MANUAL'),
  @JsonValue(r'EXIF')
  EXIF(r'EXIF'),
  @JsonValue(r'NONE')
  NONE(r'NONE');

  const LocationSource(this.value);

  final String value;

  @override
  String toString() => value;
}
