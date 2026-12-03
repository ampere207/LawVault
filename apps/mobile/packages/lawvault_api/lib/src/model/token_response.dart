//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/auth_user.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'token_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class TokenResponse {
  /// Returns a new [TokenResponse] instance.
  TokenResponse({
    required this.accessToken,

    required this.expiresIn,

    required this.user,

    this.refreshToken,
  });

  @JsonKey(name: r'accessToken', required: true, includeIfNull: false)
  final String accessToken;

  @JsonKey(name: r'expiresIn', required: true, includeIfNull: false)
  final int expiresIn;

  @JsonKey(name: r'user', required: true, includeIfNull: false)
  final AuthUser user;

  @JsonKey(name: r'refreshToken', required: false, includeIfNull: false)
  final String? refreshToken;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TokenResponse &&
          other.accessToken == accessToken &&
          other.expiresIn == expiresIn &&
          other.user == user &&
          other.refreshToken == refreshToken;

  @override
  int get hashCode =>
      accessToken.hashCode +
      expiresIn.hashCode +
      user.hashCode +
      refreshToken.hashCode;

  factory TokenResponse.fromJson(Map<String, dynamic> json) =>
      _$TokenResponseFromJson(json);

  Map<String, dynamic> toJson() => _$TokenResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
