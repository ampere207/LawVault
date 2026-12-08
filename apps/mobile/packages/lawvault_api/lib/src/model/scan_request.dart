//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'scan_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ScanRequest {
  /// Returns a new [ScanRequest] instance.
  ScanRequest({required this.kind});

  @JsonKey(name: r'kind', required: true, includeIfNull: false)
  final ScanRequestKindEnum kind;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is ScanRequest && other.kind == kind;

  @override
  int get hashCode => kind.hashCode;

  factory ScanRequest.fromJson(Map<String, dynamic> json) =>
      _$ScanRequestFromJson(json);

  Map<String, dynamic> toJson() => _$ScanRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum ScanRequestKindEnum {
  @JsonValue(r'AVAILABILITY')
  AVAILABILITY(r'AVAILABILITY'),
  @JsonValue(r'INTEGRITY')
  INTEGRITY(r'INTEGRITY');

  const ScanRequestKindEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
