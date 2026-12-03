//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'respond_transfer_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RespondTransferRequest {
  /// Returns a new [RespondTransferRequest] instance.
  RespondTransferRequest({this.reason});

  @JsonKey(name: r'reason', required: false, includeIfNull: false)
  final String? reason;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RespondTransferRequest && other.reason == reason;

  @override
  int get hashCode => reason.hashCode;

  factory RespondTransferRequest.fromJson(Map<String, dynamic> json) =>
      _$RespondTransferRequestFromJson(json);

  Map<String, dynamic> toJson() => _$RespondTransferRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
