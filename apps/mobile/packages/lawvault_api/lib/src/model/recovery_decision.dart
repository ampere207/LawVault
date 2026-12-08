//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'recovery_decision.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RecoveryDecision {
  /// Returns a new [RecoveryDecision] instance.
  RecoveryDecision({this.note});

  @JsonKey(name: r'note', required: false, includeIfNull: false)
  final String? note;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is RecoveryDecision && other.note == note;

  @override
  int get hashCode => note.hashCode;

  factory RecoveryDecision.fromJson(Map<String, dynamic> json) =>
      _$RecoveryDecisionFromJson(json);

  Map<String, dynamic> toJson() => _$RecoveryDecisionToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
