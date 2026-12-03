//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/case_member.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'case_member_list.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CaseMemberList {
  /// Returns a new [CaseMemberList] instance.
  CaseMemberList({required this.items});

  @JsonKey(name: r'items', required: true, includeIfNull: false)
  final List<CaseMember> items;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is CaseMemberList && other.items == items;

  @override
  int get hashCode => items.hashCode;

  factory CaseMemberList.fromJson(Map<String, dynamic> json) =>
      _$CaseMemberListFromJson(json);

  Map<String, dynamic> toJson() => _$CaseMemberListToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
