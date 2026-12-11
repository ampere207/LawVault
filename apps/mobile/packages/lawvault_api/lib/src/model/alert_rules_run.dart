//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'alert_rules_run.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AlertRulesRun {
  /// Returns a new [AlertRulesRun] instance.
  AlertRulesRun({this.reconcile = false});

  /// Also compare one batch of registered evidence with the ledger record.
  @JsonKey(
    defaultValue: false,
    name: r'reconcile',
    required: false,
    includeIfNull: false,
  )
  final bool? reconcile;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AlertRulesRun && other.reconcile == reconcile;

  @override
  int get hashCode => reconcile.hashCode;

  factory AlertRulesRun.fromJson(Map<String, dynamic> json) =>
      _$AlertRulesRunFromJson(json);

  Map<String, dynamic> toJson() => _$AlertRulesRunToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
