//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'public_verification_last_integrity_check.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PublicVerificationLastIntegrityCheck {
  /// Returns a new [PublicVerificationLastIntegrityCheck] instance.
  PublicVerificationLastIntegrityCheck({
    required this.result,

    required this.checkedAt,
  });

  @JsonKey(name: r'result', required: true, includeIfNull: false)
  final PublicVerificationLastIntegrityCheckResultEnum result;

  @JsonKey(name: r'checkedAt', required: true, includeIfNull: false)
  final DateTime checkedAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PublicVerificationLastIntegrityCheck &&
          other.result == result &&
          other.checkedAt == checkedAt;

  @override
  int get hashCode => result.hashCode + checkedAt.hashCode;

  factory PublicVerificationLastIntegrityCheck.fromJson(
    Map<String, dynamic> json,
  ) => _$PublicVerificationLastIntegrityCheckFromJson(json);

  Map<String, dynamic> toJson() =>
      _$PublicVerificationLastIntegrityCheckToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum PublicVerificationLastIntegrityCheckResultEnum {
  @JsonValue(r'PASS')
  PASS(r'PASS'),
  @JsonValue(r'FAIL')
  FAIL(r'FAIL'),
  @JsonValue(r'UNAVAILABLE')
  UNAVAILABLE(r'UNAVAILABLE');

  const PublicVerificationLastIntegrityCheckResultEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
