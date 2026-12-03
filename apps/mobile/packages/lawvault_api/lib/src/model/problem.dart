//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'problem.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Problem {
  /// Returns a new [Problem] instance.
  Problem({
    required this.type,

    required this.title,

    required this.status,

    this.detail,

    this.instance,

    required this.code,

    this.requestId,

    this.reason,

    this.requires,
  });

  @JsonKey(name: r'type', required: true, includeIfNull: false)
  final String type;

  @JsonKey(name: r'title', required: true, includeIfNull: false)
  final String title;

  @JsonKey(name: r'status', required: true, includeIfNull: false)
  final int status;

  @JsonKey(name: r'detail', required: false, includeIfNull: false)
  final String? detail;

  @JsonKey(name: r'instance', required: false, includeIfNull: false)
  final String? instance;

  @JsonKey(name: r'code', required: true, includeIfNull: false)
  final String code;

  @JsonKey(name: r'requestId', required: false, includeIfNull: false)
  final String? requestId;

  @JsonKey(name: r'reason', required: false, includeIfNull: false)
  final String? reason;

  @JsonKey(name: r'requires', required: false, includeIfNull: false)
  final ProblemRequiresEnum? requires;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Problem &&
          other.type == type &&
          other.title == title &&
          other.status == status &&
          other.detail == detail &&
          other.instance == instance &&
          other.code == code &&
          other.requestId == requestId &&
          other.reason == reason &&
          other.requires == requires;

  @override
  int get hashCode =>
      type.hashCode +
      title.hashCode +
      status.hashCode +
      detail.hashCode +
      instance.hashCode +
      code.hashCode +
      requestId.hashCode +
      reason.hashCode +
      requires.hashCode;

  factory Problem.fromJson(Map<String, dynamic> json) =>
      _$ProblemFromJson(json);

  Map<String, dynamic> toJson() => _$ProblemToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum ProblemRequiresEnum {
  @JsonValue(r'APPROVAL')
  APPROVAL(r'APPROVAL'),
  @JsonValue(r'MFA_STEP_UP')
  MFA_STEP_UP(r'MFA_STEP_UP');

  const ProblemRequiresEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
