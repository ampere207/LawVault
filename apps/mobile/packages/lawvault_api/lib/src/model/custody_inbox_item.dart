//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/custody_inbox_item_pending.dart';
import 'package:lawvault_api/src/model/evidence_summary.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'custody_inbox_item.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CustodyInboxItem {
  /// Returns a new [CustodyInboxItem] instance.
  CustodyInboxItem({
    required this.evidence,

    required this.caseCode,

    required this.pending,
  });

  @JsonKey(name: r'evidence', required: true, includeIfNull: false)
  final EvidenceSummary evidence;

  @JsonKey(name: r'caseCode', required: true, includeIfNull: false)
  final String caseCode;

  @JsonKey(name: r'pending', required: true, includeIfNull: true)
  final CustodyInboxItemPending? pending;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CustodyInboxItem &&
          other.evidence == evidence &&
          other.caseCode == caseCode &&
          other.pending == pending;

  @override
  int get hashCode =>
      evidence.hashCode +
      caseCode.hashCode +
      (pending == null ? 0 : pending.hashCode);

  factory CustodyInboxItem.fromJson(Map<String, dynamic> json) =>
      _$CustodyInboxItemFromJson(json);

  Map<String, dynamic> toJson() => _$CustodyInboxItemToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
