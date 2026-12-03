//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/org_code.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'initiate_transfer_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class InitiateTransferRequest {
  /// Returns a new [InitiateTransferRequest] instance.
  InitiateTransferRequest({
    required this.toOrg,

    this.toUserId,

    required this.reason,
  });

  @JsonKey(name: r'toOrg', required: true, includeIfNull: false)
  final OrgCode toOrg;

  @JsonKey(name: r'toUserId', required: false, includeIfNull: false)
  final String? toUserId;

  @JsonKey(name: r'reason', required: true, includeIfNull: false)
  final String reason;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is InitiateTransferRequest &&
          other.toOrg == toOrg &&
          other.toUserId == toUserId &&
          other.reason == reason;

  @override
  int get hashCode => toOrg.hashCode + toUserId.hashCode + reason.hashCode;

  factory InitiateTransferRequest.fromJson(Map<String, dynamic> json) =>
      _$InitiateTransferRequestFromJson(json);

  Map<String, dynamic> toJson() => _$InitiateTransferRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
