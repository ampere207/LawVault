//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/audit_batch.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'audit_batch_run.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AuditBatchRun {
  /// Returns a new [AuditBatchRun] instance.
  AuditBatchRun({required this.batches});

  @JsonKey(name: r'batches', required: true, includeIfNull: false)
  final List<AuditBatch> batches;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AuditBatchRun && other.batches == batches;

  @override
  int get hashCode => batches.hashCode;

  factory AuditBatchRun.fromJson(Map<String, dynamic> json) =>
      _$AuditBatchRunFromJson(json);

  Map<String, dynamic> toJson() => _$AuditBatchRunToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
