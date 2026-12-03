//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

enum EvidenceSource {
  @JsonValue(r'DEVICE_SIGNED')
  DEVICE_SIGNED(r'DEVICE_SIGNED'),
  @JsonValue(r'WEB_UPLOAD')
  WEB_UPLOAD(r'WEB_UPLOAD'),
  @JsonValue(r'DERIVED')
  DERIVED(r'DERIVED'),
  @JsonValue(r'IMPORTED')
  IMPORTED(r'IMPORTED');

  const EvidenceSource(this.value);

  final String value;

  @override
  String toString() => value;
}
