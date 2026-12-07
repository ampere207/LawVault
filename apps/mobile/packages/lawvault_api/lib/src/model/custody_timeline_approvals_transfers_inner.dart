//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/org_code.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'custody_timeline_approvals_transfers_inner.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CustodyTimelineApprovalsTransfersInner {
  /// Returns a new [CustodyTimelineApprovalsTransfersInner] instance.
  CustodyTimelineApprovalsTransfersInner({
    required this.toOrg,

    required this.state,
  });

  @JsonKey(name: r'toOrg', required: true, includeIfNull: false)
  final OrgCode toOrg;

  @JsonKey(name: r'state', required: true, includeIfNull: false)
  final CustodyTimelineApprovalsTransfersInnerStateEnum state;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CustodyTimelineApprovalsTransfersInner &&
          other.toOrg == toOrg &&
          other.state == state;

  @override
  int get hashCode => toOrg.hashCode + state.hashCode;

  factory CustodyTimelineApprovalsTransfersInner.fromJson(
    Map<String, dynamic> json,
  ) => _$CustodyTimelineApprovalsTransfersInnerFromJson(json);

  Map<String, dynamic> toJson() =>
      _$CustodyTimelineApprovalsTransfersInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum CustodyTimelineApprovalsTransfersInnerStateEnum {
  @JsonValue(r'REQUESTED')
  REQUESTED(r'REQUESTED'),
  @JsonValue(r'APPROVED')
  APPROVED(r'APPROVED');

  const CustodyTimelineApprovalsTransfersInnerStateEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
