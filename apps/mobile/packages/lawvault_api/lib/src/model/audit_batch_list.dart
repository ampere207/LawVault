//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/audit_batch.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'audit_batch_list.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AuditBatchList {
  /// Returns a new [AuditBatchList] instance.
  AuditBatchList({required this.items, required this.unbatchedEvents});

  @JsonKey(name: r'items', required: true, includeIfNull: false)
  final List<AuditBatch> items;

  /// Events after the last batch, waiting for the next one.
  @JsonKey(name: r'unbatchedEvents', required: true, includeIfNull: false)
  final int unbatchedEvents;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AuditBatchList &&
          other.items == items &&
          other.unbatchedEvents == unbatchedEvents;

  @override
  int get hashCode => items.hashCode + unbatchedEvents.hashCode;

  factory AuditBatchList.fromJson(Map<String, dynamic> json) =>
      _$AuditBatchListFromJson(json);

  Map<String, dynamic> toJson() => _$AuditBatchListToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
