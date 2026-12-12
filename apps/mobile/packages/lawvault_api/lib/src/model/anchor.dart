//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/anchor_network.dart';
import 'package:lawvault_api/src/model/anchor_status.dart';
import 'package:lawvault_api/src/model/anchor_leaf_kinds.dart';
import 'package:lawvault_api/src/model/anchor_ots.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'anchor.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Anchor {
  /// Returns a new [Anchor] instance.
  Anchor({
    required this.id,

    required this.batchId,

    required this.merkleRoot,

    required this.eventCount,

    required this.fromBlock,

    required this.toBlock,

    required this.network,

    required this.status,

    required this.txHash,

    required this.chainId,

    required this.contract,

    required this.chainBlockNumber,

    required this.explorerUrl,

    required this.ots,

    required this.leafKinds,

    required this.attempts,

    required this.lastError,

    required this.ledgerTxId,

    required this.createdAt,

    required this.submittedAt,

    required this.confirmedAt,

    required this.recordedAt,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'batchId', required: true, includeIfNull: false)
  final int batchId;

  @JsonKey(name: r'merkleRoot', required: true, includeIfNull: false)
  final String merkleRoot;

  @JsonKey(name: r'eventCount', required: true, includeIfNull: false)
  final int eventCount;

  @JsonKey(name: r'fromBlock', required: true, includeIfNull: false)
  final int fromBlock;

  @JsonKey(name: r'toBlock', required: true, includeIfNull: false)
  final int toBlock;

  @JsonKey(name: r'network', required: true, includeIfNull: false)
  final AnchorNetwork network;

  @JsonKey(name: r'status', required: true, includeIfNull: false)
  final AnchorStatus status;

  @JsonKey(name: r'txHash', required: true, includeIfNull: true)
  final String? txHash;

  @JsonKey(name: r'chainId', required: true, includeIfNull: true)
  final int? chainId;

  @JsonKey(name: r'contract', required: true, includeIfNull: true)
  final String? contract;

  @JsonKey(name: r'chainBlockNumber', required: true, includeIfNull: true)
  final int? chainBlockNumber;

  @JsonKey(name: r'explorerUrl', required: true, includeIfNull: true)
  final String? explorerUrl;

  @JsonKey(name: r'ots', required: true, includeIfNull: true)
  final AnchorOts? ots;

  @JsonKey(name: r'leafKinds', required: true, includeIfNull: true)
  final AnchorLeafKinds? leafKinds;

  @JsonKey(name: r'attempts', required: true, includeIfNull: false)
  final int attempts;

  @JsonKey(name: r'lastError', required: true, includeIfNull: true)
  final String? lastError;

  @JsonKey(name: r'ledgerTxId', required: true, includeIfNull: true)
  final String? ledgerTxId;

  @JsonKey(name: r'createdAt', required: true, includeIfNull: false)
  final DateTime createdAt;

  @JsonKey(name: r'submittedAt', required: true, includeIfNull: true)
  final DateTime? submittedAt;

  @JsonKey(name: r'confirmedAt', required: true, includeIfNull: true)
  final DateTime? confirmedAt;

  @JsonKey(name: r'recordedAt', required: true, includeIfNull: true)
  final DateTime? recordedAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Anchor &&
          other.id == id &&
          other.batchId == batchId &&
          other.merkleRoot == merkleRoot &&
          other.eventCount == eventCount &&
          other.fromBlock == fromBlock &&
          other.toBlock == toBlock &&
          other.network == network &&
          other.status == status &&
          other.txHash == txHash &&
          other.chainId == chainId &&
          other.contract == contract &&
          other.chainBlockNumber == chainBlockNumber &&
          other.explorerUrl == explorerUrl &&
          other.ots == ots &&
          other.leafKinds == leafKinds &&
          other.attempts == attempts &&
          other.lastError == lastError &&
          other.ledgerTxId == ledgerTxId &&
          other.createdAt == createdAt &&
          other.submittedAt == submittedAt &&
          other.confirmedAt == confirmedAt &&
          other.recordedAt == recordedAt;

  @override
  int get hashCode =>
      id.hashCode +
      batchId.hashCode +
      merkleRoot.hashCode +
      eventCount.hashCode +
      fromBlock.hashCode +
      toBlock.hashCode +
      network.hashCode +
      status.hashCode +
      (txHash == null ? 0 : txHash.hashCode) +
      (chainId == null ? 0 : chainId.hashCode) +
      (contract == null ? 0 : contract.hashCode) +
      (chainBlockNumber == null ? 0 : chainBlockNumber.hashCode) +
      (explorerUrl == null ? 0 : explorerUrl.hashCode) +
      (ots == null ? 0 : ots.hashCode) +
      (leafKinds == null ? 0 : leafKinds.hashCode) +
      attempts.hashCode +
      (lastError == null ? 0 : lastError.hashCode) +
      (ledgerTxId == null ? 0 : ledgerTxId.hashCode) +
      createdAt.hashCode +
      (submittedAt == null ? 0 : submittedAt.hashCode) +
      (confirmedAt == null ? 0 : confirmedAt.hashCode) +
      (recordedAt == null ? 0 : recordedAt.hashCode);

  factory Anchor.fromJson(Map<String, dynamic> json) => _$AnchorFromJson(json);

  Map<String, dynamic> toJson() => _$AnchorToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
