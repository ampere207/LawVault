//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/user_summary.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'user_list.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class UserList {
  /// Returns a new [UserList] instance.
  UserList({required this.items});

  @JsonKey(name: r'items', required: true, includeIfNull: false)
  final List<UserSummary> items;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is UserList && other.items == items;

  @override
  int get hashCode => items.hashCode;

  factory UserList.fromJson(Map<String, dynamic> json) =>
      _$UserListFromJson(json);

  Map<String, dynamic> toJson() => _$UserListToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
