//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/integrity_check.dart';
import 'package:lawvault_api/src/model/integrity_state.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'verify_evidence_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class VerifyEvidenceResponse {
  /// Returns a new [VerifyEvidenceResponse] instance.
  VerifyEvidenceResponse({required this.integrity, required this.checks});

  @JsonKey(name: r'integrity', required: true, includeIfNull: false)
  final IntegrityState integrity;

  @JsonKey(name: r'checks', required: true, includeIfNull: false)
  final List<IntegrityCheck> checks;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is VerifyEvidenceResponse &&
          other.integrity == integrity &&
          other.checks == checks;

  @override
  int get hashCode => integrity.hashCode + checks.hashCode;

  factory VerifyEvidenceResponse.fromJson(Map<String, dynamic> json) =>
      _$VerifyEvidenceResponseFromJson(json);

  Map<String, dynamic> toJson() => _$VerifyEvidenceResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
