//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/copy_state.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'stored_copy.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class StoredCopy {
  /// Returns a new [StoredCopy] instance.
  StoredCopy({
    required this.id,

    required this.evidenceId,

    required this.evidenceCode,

    required this.backend,

    required this.isPrimary,

    required this.state,

    required this.stateSince,

    required this.lastCheckedAt,

    required this.lastVerifiedAt,

    required this.recoverable,

    required this.pendingRecoveryId,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'evidenceId', required: true, includeIfNull: false)
  final String evidenceId;

  @JsonKey(name: r'evidenceCode', required: true, includeIfNull: false)
  final String evidenceCode;

  @JsonKey(name: r'backend', required: true, includeIfNull: false)
  final StoredCopyBackendEnum backend;

  @JsonKey(name: r'isPrimary', required: true, includeIfNull: false)
  final bool isPrimary;

  @JsonKey(name: r'state', required: true, includeIfNull: false)
  final CopyState state;

  /// When the current state was first detected.
  @JsonKey(name: r'stateSince', required: true, includeIfNull: true)
  final DateTime? stateSince;

  @JsonKey(name: r'lastCheckedAt', required: true, includeIfNull: true)
  final DateTime? lastCheckedAt;

  /// Last time its hash was checked and matched.
  @JsonKey(name: r'lastVerifiedAt', required: true, includeIfNull: true)
  final DateTime? lastVerifiedAt;

  /// MISSING or CORRUPT, and another copy of the item is HEALTHY to recover from.
  @JsonKey(name: r'recoverable', required: true, includeIfNull: false)
  final bool recoverable;

  @JsonKey(name: r'pendingRecoveryId', required: true, includeIfNull: true)
  final String? pendingRecoveryId;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StoredCopy &&
          other.id == id &&
          other.evidenceId == evidenceId &&
          other.evidenceCode == evidenceCode &&
          other.backend == backend &&
          other.isPrimary == isPrimary &&
          other.state == state &&
          other.stateSince == stateSince &&
          other.lastCheckedAt == lastCheckedAt &&
          other.lastVerifiedAt == lastVerifiedAt &&
          other.recoverable == recoverable &&
          other.pendingRecoveryId == pendingRecoveryId;

  @override
  int get hashCode =>
      id.hashCode +
      evidenceId.hashCode +
      evidenceCode.hashCode +
      backend.hashCode +
      isPrimary.hashCode +
      state.hashCode +
      (stateSince == null ? 0 : stateSince.hashCode) +
      (lastCheckedAt == null ? 0 : lastCheckedAt.hashCode) +
      (lastVerifiedAt == null ? 0 : lastVerifiedAt.hashCode) +
      recoverable.hashCode +
      (pendingRecoveryId == null ? 0 : pendingRecoveryId.hashCode);

  factory StoredCopy.fromJson(Map<String, dynamic> json) =>
      _$StoredCopyFromJson(json);

  Map<String, dynamic> toJson() => _$StoredCopyToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum StoredCopyBackendEnum {
  @JsonValue(r'IPFS')
  IPFS(r'IPFS'),
  @JsonValue(r'S3')
  S3(r'S3'),
  @JsonValue(r'LOCAL')
  LOCAL(r'LOCAL');

  const StoredCopyBackendEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
