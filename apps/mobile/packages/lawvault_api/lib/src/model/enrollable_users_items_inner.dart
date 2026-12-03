//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'enrollable_users_items_inner.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class EnrollableUsersItemsInner {
  /// Returns a new [EnrollableUsersItemsInner] instance.
  EnrollableUsersItemsInner({
    required this.id,

    required this.name,

    required this.username,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final String name;

  @JsonKey(name: r'username', required: true, includeIfNull: false)
  final String username;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EnrollableUsersItemsInner &&
          other.id == id &&
          other.name == name &&
          other.username == username;

  @override
  int get hashCode => id.hashCode + name.hashCode + username.hashCode;

  factory EnrollableUsersItemsInner.fromJson(Map<String, dynamic> json) =>
      _$EnrollableUsersItemsInnerFromJson(json);

  Map<String, dynamic> toJson() => _$EnrollableUsersItemsInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
