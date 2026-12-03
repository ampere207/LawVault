//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'qr_issue.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class QrIssue {
  /// Returns a new [QrIssue] instance.
  QrIssue({required this.token, required this.url});

  @JsonKey(name: r'token', required: true, includeIfNull: false)
  final String token;

  /// Public verify-portal link to encode in the QR code.
  @JsonKey(name: r'url', required: true, includeIfNull: false)
  final String url;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is QrIssue && other.token == token && other.url == url;

  @override
  int get hashCode => token.hashCode + url.hashCode;

  factory QrIssue.fromJson(Map<String, dynamic> json) =>
      _$QrIssueFromJson(json);

  Map<String, dynamic> toJson() => _$QrIssueToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
