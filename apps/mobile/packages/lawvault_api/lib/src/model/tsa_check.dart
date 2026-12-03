//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'tsa_check.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class TsaCheck {
  /// Returns a new [TsaCheck] instance.
  TsaCheck({
    required this.evidenceId,

    required this.sha256,

    required this.tsaName,

    required this.genTime,

    required this.tokenSha256,

    required this.verified,

    required this.detail,
  });

  @JsonKey(name: r'evidenceId', required: true, includeIfNull: false)
  final String evidenceId;

  @JsonKey(name: r'sha256', required: true, includeIfNull: false)
  final String sha256;

  @JsonKey(name: r'tsaName', required: true, includeIfNull: false)
  final String tsaName;

  @JsonKey(name: r'genTime', required: true, includeIfNull: false)
  final DateTime genTime;

  @JsonKey(name: r'tokenSha256', required: true, includeIfNull: false)
  final String tokenSha256;

  /// Re-verified now against the configured TSA CA.
  @JsonKey(name: r'verified', required: true, includeIfNull: false)
  final bool verified;

  @JsonKey(name: r'detail', required: true, includeIfNull: true)
  final String? detail;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TsaCheck &&
          other.evidenceId == evidenceId &&
          other.sha256 == sha256 &&
          other.tsaName == tsaName &&
          other.genTime == genTime &&
          other.tokenSha256 == tokenSha256 &&
          other.verified == verified &&
          other.detail == detail;

  @override
  int get hashCode =>
      evidenceId.hashCode +
      sha256.hashCode +
      tsaName.hashCode +
      genTime.hashCode +
      tokenSha256.hashCode +
      verified.hashCode +
      (detail == null ? 0 : detail.hashCode);

  factory TsaCheck.fromJson(Map<String, dynamic> json) =>
      _$TsaCheckFromJson(json);

  Map<String, dynamic> toJson() => _$TsaCheckToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
