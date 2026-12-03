//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'mfa_enroll_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MfaEnrollRequest {
  /// Returns a new [MfaEnrollRequest] instance.
  MfaEnrollRequest({required this.mfaToken});

  @JsonKey(name: r'mfaToken', required: true, includeIfNull: false)
  final String mfaToken;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MfaEnrollRequest && other.mfaToken == mfaToken;

  @override
  int get hashCode => mfaToken.hashCode;

  factory MfaEnrollRequest.fromJson(Map<String, dynamic> json) =>
      _$MfaEnrollRequestFromJson(json);

  Map<String, dynamic> toJson() => _$MfaEnrollRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
