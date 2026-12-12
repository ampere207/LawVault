//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'audit_batch.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AuditBatch {
  /// Returns a new [AuditBatch] instance.
  AuditBatch({
    required this.id,

    required this.number,

    required this.fromSeq,

    required this.toSeq,

    required this.eventCount,

    required this.merkleRoot,

    required this.status,

    required this.ledgerTxId,

    required this.lastError,

    required this.createdAt,

    required this.recordedAt,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'number', required: true, includeIfNull: false)
  final int number;

  @JsonKey(name: r'fromSeq', required: true, includeIfNull: false)
  final String fromSeq;

  @JsonKey(name: r'toSeq', required: true, includeIfNull: false)
  final String toSeq;

  @JsonKey(name: r'eventCount', required: true, includeIfNull: false)
  final int eventCount;

  @JsonKey(name: r'merkleRoot', required: true, includeIfNull: false)
  final String merkleRoot;

  @JsonKey(name: r'status', required: true, includeIfNull: false)
  final AuditBatchStatusEnum status;

  @JsonKey(name: r'ledgerTxId', required: true, includeIfNull: true)
  final String? ledgerTxId;

  @JsonKey(name: r'lastError', required: true, includeIfNull: true)
  final String? lastError;

  @JsonKey(name: r'createdAt', required: true, includeIfNull: false)
  final DateTime createdAt;

  @JsonKey(name: r'recordedAt', required: true, includeIfNull: true)
  final DateTime? recordedAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AuditBatch &&
          other.id == id &&
          other.number == number &&
          other.fromSeq == fromSeq &&
          other.toSeq == toSeq &&
          other.eventCount == eventCount &&
          other.merkleRoot == merkleRoot &&
          other.status == status &&
          other.ledgerTxId == ledgerTxId &&
          other.lastError == lastError &&
          other.createdAt == createdAt &&
          other.recordedAt == recordedAt;

  @override
  int get hashCode =>
      id.hashCode +
      number.hashCode +
      fromSeq.hashCode +
      toSeq.hashCode +
      eventCount.hashCode +
      merkleRoot.hashCode +
      status.hashCode +
      (ledgerTxId == null ? 0 : ledgerTxId.hashCode) +
      (lastError == null ? 0 : lastError.hashCode) +
      createdAt.hashCode +
      (recordedAt == null ? 0 : recordedAt.hashCode);

  factory AuditBatch.fromJson(Map<String, dynamic> json) =>
      _$AuditBatchFromJson(json);

  Map<String, dynamic> toJson() => _$AuditBatchToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum AuditBatchStatusEnum {
  @JsonValue(r'RECORDING')
  RECORDING(r'RECORDING'),
  @JsonValue(r'RECORDED')
  RECORDED(r'RECORDED'),
  @JsonValue(r'FAILED')
  FAILED(r'FAILED');

  const AuditBatchStatusEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
