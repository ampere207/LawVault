//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/person_ref.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'approval_decisions_inner.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ApprovalDecisionsInner {
  /// Returns a new [ApprovalDecisionsInner] instance.
  ApprovalDecisionsInner({
    required this.user,

    required this.decision,

    required this.note,

    required this.at,
  });

  @JsonKey(name: r'user', required: true, includeIfNull: true)
  final PersonRef? user;

  @JsonKey(name: r'decision', required: true, includeIfNull: false)
  final ApprovalDecisionsInnerDecisionEnum decision;

  @JsonKey(name: r'note', required: true, includeIfNull: true)
  final String? note;

  @JsonKey(name: r'at', required: true, includeIfNull: false)
  final DateTime at;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ApprovalDecisionsInner &&
          other.user == user &&
          other.decision == decision &&
          other.note == note &&
          other.at == at;

  @override
  int get hashCode =>
      (user == null ? 0 : user.hashCode) +
      decision.hashCode +
      (note == null ? 0 : note.hashCode) +
      at.hashCode;

  factory ApprovalDecisionsInner.fromJson(Map<String, dynamic> json) =>
      _$ApprovalDecisionsInnerFromJson(json);

  Map<String, dynamic> toJson() => _$ApprovalDecisionsInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum ApprovalDecisionsInnerDecisionEnum {
  @JsonValue(r'APPROVE')
  APPROVE(r'APPROVE'),
  @JsonValue(r'REJECT')
  REJECT(r'REJECT');

  const ApprovalDecisionsInnerDecisionEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
