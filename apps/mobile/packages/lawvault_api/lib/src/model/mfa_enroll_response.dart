//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'mfa_enroll_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MfaEnrollResponse {
  /// Returns a new [MfaEnrollResponse] instance.
  MfaEnrollResponse({
    required this.otpauthUri,

    required this.secret,

    required this.issuer,

    required this.account,
  });

  @JsonKey(name: r'otpauthUri', required: true, includeIfNull: false)
  final String otpauthUri;

  @JsonKey(name: r'secret', required: true, includeIfNull: false)
  final String secret;

  @JsonKey(name: r'issuer', required: true, includeIfNull: false)
  final String issuer;

  @JsonKey(name: r'account', required: true, includeIfNull: false)
  final String account;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MfaEnrollResponse &&
          other.otpauthUri == otpauthUri &&
          other.secret == secret &&
          other.issuer == issuer &&
          other.account == account;

  @override
  int get hashCode =>
      otpauthUri.hashCode +
      secret.hashCode +
      issuer.hashCode +
      account.hashCode;

  factory MfaEnrollResponse.fromJson(Map<String, dynamic> json) =>
      _$MfaEnrollResponseFromJson(json);

  Map<String, dynamic> toJson() => _$MfaEnrollResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
