//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'decide_approval_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class DecideApprovalRequest {
  /// Returns a new [DecideApprovalRequest] instance.
  DecideApprovalRequest({required this.decision, this.note});

  @JsonKey(name: r'decision', required: true, includeIfNull: false)
  final DecideApprovalRequestDecisionEnum decision;

  @JsonKey(name: r'note', required: false, includeIfNull: false)
  final String? note;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DecideApprovalRequest &&
          other.decision == decision &&
          other.note == note;

  @override
  int get hashCode => decision.hashCode + note.hashCode;

  factory DecideApprovalRequest.fromJson(Map<String, dynamic> json) =>
      _$DecideApprovalRequestFromJson(json);

  Map<String, dynamic> toJson() => _$DecideApprovalRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum DecideApprovalRequestDecisionEnum {
  @JsonValue(r'APPROVE')
  APPROVE(r'APPROVE'),
  @JsonValue(r'REJECT')
  REJECT(r'REJECT');

  const DecideApprovalRequestDecisionEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
