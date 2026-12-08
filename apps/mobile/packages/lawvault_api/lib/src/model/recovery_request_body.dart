//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'recovery_request_body.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RecoveryRequestBody {
  /// Returns a new [RecoveryRequestBody] instance.
  RecoveryRequestBody({required this.storageObjectId, required this.reason});

  @JsonKey(name: r'storageObjectId', required: true, includeIfNull: false)
  final String storageObjectId;

  @JsonKey(name: r'reason', required: true, includeIfNull: false)
  final String reason;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RecoveryRequestBody &&
          other.storageObjectId == storageObjectId &&
          other.reason == reason;

  @override
  int get hashCode => storageObjectId.hashCode + reason.hashCode;

  factory RecoveryRequestBody.fromJson(Map<String, dynamic> json) =>
      _$RecoveryRequestBodyFromJson(json);

  Map<String, dynamic> toJson() => _$RecoveryRequestBodyToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
