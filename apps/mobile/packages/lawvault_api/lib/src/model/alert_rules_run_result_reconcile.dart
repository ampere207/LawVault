//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'alert_rules_run_result_reconcile.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AlertRulesRunResultReconcile {
  /// Returns a new [AlertRulesRunResultReconcile] instance.
  AlertRulesRunResultReconcile({
    required this.checked,

    required this.diverged,

    required this.unavailable,
  });

  @JsonKey(name: r'checked', required: true, includeIfNull: false)
  final int checked;

  @JsonKey(name: r'diverged', required: true, includeIfNull: false)
  final int diverged;

  /// The ledger did not answer: an outage, not divergence; resumes next run.
  @JsonKey(name: r'unavailable', required: true, includeIfNull: false)
  final bool unavailable;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AlertRulesRunResultReconcile &&
          other.checked == checked &&
          other.diverged == diverged &&
          other.unavailable == unavailable;

  @override
  int get hashCode =>
      checked.hashCode + diverged.hashCode + unavailable.hashCode;

  factory AlertRulesRunResultReconcile.fromJson(Map<String, dynamic> json) =>
      _$AlertRulesRunResultReconcileFromJson(json);

  Map<String, dynamic> toJson() => _$AlertRulesRunResultReconcileToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
