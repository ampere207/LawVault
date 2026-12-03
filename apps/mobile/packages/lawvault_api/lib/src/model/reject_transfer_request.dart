//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'reject_transfer_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RejectTransferRequest {
  /// Returns a new [RejectTransferRequest] instance.
  RejectTransferRequest({required this.reason});

  @JsonKey(name: r'reason', required: true, includeIfNull: false)
  final String reason;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RejectTransferRequest && other.reason == reason;

  @override
  int get hashCode => reason.hashCode;

  factory RejectTransferRequest.fromJson(Map<String, dynamic> json) =>
      _$RejectTransferRequestFromJson(json);

  Map<String, dynamic> toJson() => _$RejectTransferRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
