//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'enroll_code.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class EnrollCode {
  /// Returns a new [EnrollCode] instance.
  EnrollCode({
    required this.code,

    required this.userId,

    required this.expiresAt,
  });

  /// Shown once; give it to the officer. Single use.
  @JsonKey(name: r'code', required: true, includeIfNull: false)
  final String code;

  @JsonKey(name: r'userId', required: true, includeIfNull: false)
  final String userId;

  @JsonKey(name: r'expiresAt', required: true, includeIfNull: false)
  final DateTime expiresAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EnrollCode &&
          other.code == code &&
          other.userId == userId &&
          other.expiresAt == expiresAt;

  @override
  int get hashCode => code.hashCode + userId.hashCode + expiresAt.hashCode;

  factory EnrollCode.fromJson(Map<String, dynamic> json) =>
      _$EnrollCodeFromJson(json);

  Map<String, dynamic> toJson() => _$EnrollCodeToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
