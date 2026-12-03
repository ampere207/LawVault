//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/role.dart';
import 'package:lawvault_api/src/model/user_status.dart';
import 'package:lawvault_api/src/model/org_code.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'user_summary.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class UserSummary {
  /// Returns a new [UserSummary] instance.
  UserSummary({
    required this.id,

    required this.username,

    required this.name,

    required this.email,

    required this.org,

    required this.roles,

    required this.status,

    required this.mfaEnrolled,

    required this.lastLoginAt,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'username', required: true, includeIfNull: false)
  final String username;

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final String name;

  @JsonKey(name: r'email', required: true, includeIfNull: false)
  final String email;

  @JsonKey(name: r'org', required: true, includeIfNull: false)
  final OrgCode org;

  @JsonKey(name: r'roles', required: true, includeIfNull: false)
  final List<Role> roles;

  @JsonKey(name: r'status', required: true, includeIfNull: false)
  final UserStatus status;

  @JsonKey(name: r'mfaEnrolled', required: true, includeIfNull: false)
  final bool mfaEnrolled;

  @JsonKey(name: r'lastLoginAt', required: true, includeIfNull: true)
  final DateTime? lastLoginAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserSummary &&
          other.id == id &&
          other.username == username &&
          other.name == name &&
          other.email == email &&
          other.org == org &&
          other.roles == roles &&
          other.status == status &&
          other.mfaEnrolled == mfaEnrolled &&
          other.lastLoginAt == lastLoginAt;

  @override
  int get hashCode =>
      id.hashCode +
      username.hashCode +
      name.hashCode +
      email.hashCode +
      org.hashCode +
      roles.hashCode +
      status.hashCode +
      mfaEnrolled.hashCode +
      (lastLoginAt == null ? 0 : lastLoginAt.hashCode);

  factory UserSummary.fromJson(Map<String, dynamic> json) =>
      _$UserSummaryFromJson(json);

  Map<String, dynamic> toJson() => _$UserSummaryToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
