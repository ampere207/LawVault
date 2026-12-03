//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/org_code.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'custody_inbox_item_pending.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CustodyInboxItemPending {
  /// Returns a new [CustodyInboxItemPending] instance.
  CustodyInboxItemPending({
    required this.seq,

    required this.kind,

    required this.fromOrg,
  });

  @JsonKey(name: r'seq', required: true, includeIfNull: false)
  final int seq;

  @JsonKey(name: r'kind', required: true, includeIfNull: false)
  final CustodyInboxItemPendingKindEnum kind;

  @JsonKey(name: r'fromOrg', required: true, includeIfNull: true)
  final OrgCode? fromOrg;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CustodyInboxItemPending &&
          other.seq == seq &&
          other.kind == kind &&
          other.fromOrg == fromOrg;

  @override
  int get hashCode =>
      seq.hashCode + kind.hashCode + (fromOrg == null ? 0 : fromOrg.hashCode);

  factory CustodyInboxItemPending.fromJson(Map<String, dynamic> json) =>
      _$CustodyInboxItemPendingFromJson(json);

  Map<String, dynamic> toJson() => _$CustodyInboxItemPendingToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum CustodyInboxItemPendingKindEnum {
  @JsonValue(r'TRANSFER')
  TRANSFER(r'TRANSFER'),
  @JsonValue(r'COURT')
  COURT(r'COURT');

  const CustodyInboxItemPendingKindEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
