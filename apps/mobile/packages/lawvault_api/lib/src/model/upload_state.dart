//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

enum UploadState {
  @JsonValue(r'RECEIVING')
  RECEIVING(r'RECEIVING'),
  @JsonValue(r'FINALIZING')
  FINALIZING(r'FINALIZING'),
  @JsonValue(r'DONE')
  DONE(r'DONE'),
  @JsonValue(r'FAILED')
  FAILED(r'FAILED');

  const UploadState(this.value);

  final String value;

  @override
  String toString() => value;
}
