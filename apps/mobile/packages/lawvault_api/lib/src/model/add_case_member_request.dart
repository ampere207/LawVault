//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'add_case_member_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AddCaseMemberRequest {
  /// Returns a new [AddCaseMemberRequest] instance.
  AddCaseMemberRequest({required this.userId, required this.caseRole});

  @JsonKey(name: r'userId', required: true, includeIfNull: false)
  final String userId;

  @JsonKey(name: r'caseRole', required: true, includeIfNull: false)
  final AddCaseMemberRequestCaseRoleEnum caseRole;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AddCaseMemberRequest &&
          other.userId == userId &&
          other.caseRole == caseRole;

  @override
  int get hashCode => userId.hashCode + caseRole.hashCode;

  factory AddCaseMemberRequest.fromJson(Map<String, dynamic> json) =>
      _$AddCaseMemberRequestFromJson(json);

  Map<String, dynamic> toJson() => _$AddCaseMemberRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum AddCaseMemberRequestCaseRoleEnum {
  @JsonValue(r'MEMBER')
  MEMBER(r'MEMBER'),
  @JsonValue(r'ANALYST')
  ANALYST(r'ANALYST'),
  @JsonValue(r'REVIEWER')
  REVIEWER(r'REVIEWER');

  const AddCaseMemberRequestCaseRoleEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
