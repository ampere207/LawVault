//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'login_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class LoginResponse {
  /// Returns a new [LoginResponse] instance.
  LoginResponse({required this.stage, required this.mfaToken});

  @JsonKey(name: r'stage', required: true, includeIfNull: false)
  final LoginResponseStageEnum stage;

  @JsonKey(name: r'mfaToken', required: true, includeIfNull: false)
  final String mfaToken;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LoginResponse &&
          other.stage == stage &&
          other.mfaToken == mfaToken;

  @override
  int get hashCode => stage.hashCode + mfaToken.hashCode;

  factory LoginResponse.fromJson(Map<String, dynamic> json) =>
      _$LoginResponseFromJson(json);

  Map<String, dynamic> toJson() => _$LoginResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum LoginResponseStageEnum {
  @JsonValue(r'MFA_VERIFY')
  MFA_VERIFY(r'MFA_VERIFY'),
  @JsonValue(r'MFA_ENROLL')
  MFA_ENROLL(r'MFA_ENROLL');

  const LoginResponseStageEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
