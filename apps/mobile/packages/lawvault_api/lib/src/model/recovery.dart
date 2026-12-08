//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/recovery_status.dart';
import 'package:lawvault_api/src/model/copy_state.dart';
import 'package:lawvault_api/src/model/person_ref.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'recovery.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Recovery {
  /// Returns a new [Recovery] instance.
  Recovery({
    required this.id,

    required this.evidenceId,

    required this.evidenceCode,

    required this.storageObjectId,

    required this.backend,

    required this.condition,

    required this.reason,

    required this.status,

    required this.requestedBy,

    required this.requestedAt,

    required this.decidedBy,

    required this.decidedAt,

    required this.decisionNote,

    required this.newStorageObjectId,

    required this.recoveredSha256,

    required this.failureCode,

    required this.executedAt,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'evidenceId', required: true, includeIfNull: false)
  final String evidenceId;

  @JsonKey(name: r'evidenceCode', required: true, includeIfNull: false)
  final String evidenceCode;

  @JsonKey(name: r'storageObjectId', required: true, includeIfNull: false)
  final String storageObjectId;

  @JsonKey(name: r'backend', required: true, includeIfNull: false)
  final RecoveryBackendEnum backend;

  @JsonKey(name: r'condition', required: true, includeIfNull: false)
  final CopyState condition;

  @JsonKey(name: r'reason', required: true, includeIfNull: false)
  final String reason;

  @JsonKey(name: r'status', required: true, includeIfNull: false)
  final RecoveryStatus status;

  @JsonKey(name: r'requestedBy', required: true, includeIfNull: true)
  final PersonRef? requestedBy;

  @JsonKey(name: r'requestedAt', required: true, includeIfNull: false)
  final DateTime requestedAt;

  @JsonKey(name: r'decidedBy', required: true, includeIfNull: true)
  final PersonRef? decidedBy;

  @JsonKey(name: r'decidedAt', required: true, includeIfNull: true)
  final DateTime? decidedAt;

  @JsonKey(name: r'decisionNote', required: true, includeIfNull: true)
  final String? decisionNote;

  @JsonKey(name: r'newStorageObjectId', required: true, includeIfNull: true)
  final String? newStorageObjectId;

  /// Ciphertext SHA-256 of the restored copy, read back; equals the recorded one.
  @JsonKey(name: r'recoveredSha256', required: true, includeIfNull: true)
  final String? recoveredSha256;

  @JsonKey(name: r'failureCode', required: true, includeIfNull: true)
  final String? failureCode;

  @JsonKey(name: r'executedAt', required: true, includeIfNull: true)
  final DateTime? executedAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Recovery &&
          other.id == id &&
          other.evidenceId == evidenceId &&
          other.evidenceCode == evidenceCode &&
          other.storageObjectId == storageObjectId &&
          other.backend == backend &&
          other.condition == condition &&
          other.reason == reason &&
          other.status == status &&
          other.requestedBy == requestedBy &&
          other.requestedAt == requestedAt &&
          other.decidedBy == decidedBy &&
          other.decidedAt == decidedAt &&
          other.decisionNote == decisionNote &&
          other.newStorageObjectId == newStorageObjectId &&
          other.recoveredSha256 == recoveredSha256 &&
          other.failureCode == failureCode &&
          other.executedAt == executedAt;

  @override
  int get hashCode =>
      id.hashCode +
      evidenceId.hashCode +
      evidenceCode.hashCode +
      storageObjectId.hashCode +
      backend.hashCode +
      condition.hashCode +
      reason.hashCode +
      status.hashCode +
      (requestedBy == null ? 0 : requestedBy.hashCode) +
      requestedAt.hashCode +
      (decidedBy == null ? 0 : decidedBy.hashCode) +
      (decidedAt == null ? 0 : decidedAt.hashCode) +
      (decisionNote == null ? 0 : decisionNote.hashCode) +
      (newStorageObjectId == null ? 0 : newStorageObjectId.hashCode) +
      (recoveredSha256 == null ? 0 : recoveredSha256.hashCode) +
      (failureCode == null ? 0 : failureCode.hashCode) +
      (executedAt == null ? 0 : executedAt.hashCode);

  factory Recovery.fromJson(Map<String, dynamic> json) =>
      _$RecoveryFromJson(json);

  Map<String, dynamic> toJson() => _$RecoveryToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum RecoveryBackendEnum {
  @JsonValue(r'IPFS')
  IPFS(r'IPFS'),
  @JsonValue(r'S3')
  S3(r'S3'),
  @JsonValue(r'LOCAL')
  LOCAL(r'LOCAL');

  const RecoveryBackendEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
