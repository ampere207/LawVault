//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/role.dart';
import 'package:lawvault_api/src/model/person_ref.dart';
import 'package:lawvault_api/src/model/case_role.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'case_member.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CaseMember {
  /// Returns a new [CaseMember] instance.
  CaseMember({
    required this.user,

    required this.roles,

    required this.caseRole,

    required this.addedAt,
  });

  @JsonKey(name: r'user', required: true, includeIfNull: false)
  final PersonRef user;

  @JsonKey(name: r'roles', required: true, includeIfNull: false)
  final List<Role> roles;

  @JsonKey(name: r'caseRole', required: true, includeIfNull: false)
  final CaseRole caseRole;

  @JsonKey(name: r'addedAt', required: true, includeIfNull: false)
  final DateTime addedAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CaseMember &&
          other.user == user &&
          other.roles == roles &&
          other.caseRole == caseRole &&
          other.addedAt == addedAt;

  @override
  int get hashCode =>
      user.hashCode + roles.hashCode + caseRole.hashCode + addedAt.hashCode;

  factory CaseMember.fromJson(Map<String, dynamic> json) =>
      _$CaseMemberFromJson(json);

  Map<String, dynamic> toJson() => _$CaseMemberToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
