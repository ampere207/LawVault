//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

enum ExtractedKind {
  @JsonValue(r'OCR_TEXT')
  OCR_TEXT(r'OCR_TEXT'),
  @JsonValue(r'TRANSCRIPT')
  TRANSCRIPT(r'TRANSCRIPT'),
  @JsonValue(r'OBJECTS')
  OBJECTS(r'OBJECTS'),
  @JsonValue(r'PLATES')
  PLATES(r'PLATES'),
  @JsonValue(r'KEYFRAMES')
  KEYFRAMES(r'KEYFRAMES'),
  @JsonValue(r'EXIF')
  EXIF(r'EXIF'),
  @JsonValue(r'DOC_META')
  DOC_META(r'DOC_META'),
  @JsonValue(r'DOC_TEXT')
  DOC_TEXT(r'DOC_TEXT'),
  @JsonValue(r'ENTITIES')
  ENTITIES(r'ENTITIES'),
  @JsonValue(r'PHASH')
  PHASH(r'PHASH'),
  @JsonValue(r'ELA')
  ELA(r'ELA'),
  @JsonValue(r'MEDIA_INFO')
  MEDIA_INFO(r'MEDIA_INFO');

  const ExtractedKind(this.value);

  final String value;

  @override
  String toString() => value;
}
