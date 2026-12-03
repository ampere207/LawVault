//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'capture_status_tsa.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CaptureStatusTsa {
  /// Returns a new [CaptureStatusTsa] instance.
  CaptureStatusTsa({
    required this.genTime,

    required this.tsaName,

    required this.verified,
  });

  @JsonKey(name: r'genTime', required: true, includeIfNull: false)
  final DateTime genTime;

  @JsonKey(name: r'tsaName', required: true, includeIfNull: false)
  final String tsaName;

  @JsonKey(name: r'verified', required: true, includeIfNull: false)
  final bool verified;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CaptureStatusTsa &&
          other.genTime == genTime &&
          other.tsaName == tsaName &&
          other.verified == verified;

  @override
  int get hashCode => genTime.hashCode + tsaName.hashCode + verified.hashCode;

  factory CaptureStatusTsa.fromJson(Map<String, dynamic> json) =>
      _$CaptureStatusTsaFromJson(json);

  Map<String, dynamic> toJson() => _$CaptureStatusTsaToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
