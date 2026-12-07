//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'approval_can.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ApprovalCan {
  /// Returns a new [ApprovalCan] instance.
  ApprovalCan({required this.decide, required this.cancel});

  @JsonKey(name: r'decide', required: true, includeIfNull: false)
  final bool decide;

  @JsonKey(name: r'cancel', required: true, includeIfNull: false)
  final bool cancel;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ApprovalCan && other.decide == decide && other.cancel == cancel;

  @override
  int get hashCode => decide.hashCode + cancel.hashCode;

  factory ApprovalCan.fromJson(Map<String, dynamic> json) =>
      _$ApprovalCanFromJson(json);

  Map<String, dynamic> toJson() => _$ApprovalCanToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
