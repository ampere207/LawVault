//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/case_member_candidate_list_items_inner.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'case_member_candidate_list.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CaseMemberCandidateList {
  /// Returns a new [CaseMemberCandidateList] instance.
  CaseMemberCandidateList({required this.items});

  @JsonKey(name: r'items', required: true, includeIfNull: false)
  final List<CaseMemberCandidateListItemsInner> items;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CaseMemberCandidateList && other.items == items;

  @override
  int get hashCode => items.hashCode;

  factory CaseMemberCandidateList.fromJson(Map<String, dynamic> json) =>
      _$CaseMemberCandidateListFromJson(json);

  Map<String, dynamic> toJson() => _$CaseMemberCandidateListToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
