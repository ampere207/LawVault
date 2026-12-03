//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/enrollable_users_items_inner.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'enrollable_users.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class EnrollableUsers {
  /// Returns a new [EnrollableUsers] instance.
  EnrollableUsers({required this.items});

  @JsonKey(name: r'items', required: true, includeIfNull: false)
  final List<EnrollableUsersItemsInner> items;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EnrollableUsers && other.items == items;

  @override
  int get hashCode => items.hashCode;

  factory EnrollableUsers.fromJson(Map<String, dynamic> json) =>
      _$EnrollableUsersFromJson(json);

  Map<String, dynamic> toJson() => _$EnrollableUsersToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
