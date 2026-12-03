//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/org_code.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'person_ref.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PersonRef {
  /// Returns a new [PersonRef] instance.
  PersonRef({
    required this.id,

    required this.name,

    required this.username,

    required this.org,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final String name;

  @JsonKey(name: r'username', required: true, includeIfNull: false)
  final String username;

  @JsonKey(name: r'org', required: true, includeIfNull: false)
  final OrgCode org;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PersonRef &&
          other.id == id &&
          other.name == name &&
          other.username == username &&
          other.org == org;

  @override
  int get hashCode =>
      id.hashCode + name.hashCode + username.hashCode + org.hashCode;

  factory PersonRef.fromJson(Map<String, dynamic> json) =>
      _$PersonRefFromJson(json);

  Map<String, dynamic> toJson() => _$PersonRefToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
