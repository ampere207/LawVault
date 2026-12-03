//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/role.dart';
import 'package:lawvault_api/src/model/org_code.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'case_member_candidate_list_items_inner.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CaseMemberCandidateListItemsInner {
  /// Returns a new [CaseMemberCandidateListItemsInner] instance.
  CaseMemberCandidateListItemsInner({
    required this.id,

    required this.username,

    required this.name,

    required this.org,

    required this.roles,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'username', required: true, includeIfNull: false)
  final String username;

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final String name;

  @JsonKey(name: r'org', required: true, includeIfNull: false)
  final OrgCode org;

  @JsonKey(name: r'roles', required: true, includeIfNull: false)
  final List<Role> roles;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CaseMemberCandidateListItemsInner &&
          other.id == id &&
          other.username == username &&
          other.name == name &&
          other.org == org &&
          other.roles == roles;

  @override
  int get hashCode =>
      id.hashCode +
      username.hashCode +
      name.hashCode +
      org.hashCode +
      roles.hashCode;

  factory CaseMemberCandidateListItemsInner.fromJson(
    Map<String, dynamic> json,
  ) => _$CaseMemberCandidateListItemsInnerFromJson(json);

  Map<String, dynamic> toJson() =>
      _$CaseMemberCandidateListItemsInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
