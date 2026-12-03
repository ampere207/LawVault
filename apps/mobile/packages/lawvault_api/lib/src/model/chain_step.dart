//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/chain_step_via.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'chain_step.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ChainStep {
  /// Returns a new [ChainStep] instance.
  ChainStep({
    required this.evidenceId,

    required this.code,

    required this.time,

    required this.flags,

    required this.via,
  });

  @JsonKey(name: r'evidenceId', required: true, includeIfNull: false)
  final String evidenceId;

  @JsonKey(name: r'code', required: true, includeIfNull: false)
  final String code;

  @JsonKey(name: r'time', required: true, includeIfNull: true)
  final String? time;

  /// Gaps and conflicts, e.g. \"impossible travel: 12.0 km in 3 min\".
  @JsonKey(name: r'flags', required: true, includeIfNull: false)
  final List<String> flags;

  @JsonKey(name: r'via', required: true, includeIfNull: true)
  final ChainStepVia? via;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ChainStep &&
          other.evidenceId == evidenceId &&
          other.code == code &&
          other.time == time &&
          other.flags == flags &&
          other.via == via;

  @override
  int get hashCode =>
      evidenceId.hashCode +
      code.hashCode +
      (time == null ? 0 : time.hashCode) +
      flags.hashCode +
      (via == null ? 0 : via.hashCode);

  factory ChainStep.fromJson(Map<String, dynamic> json) =>
      _$ChainStepFromJson(json);

  Map<String, dynamic> toJson() => _$ChainStepToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
