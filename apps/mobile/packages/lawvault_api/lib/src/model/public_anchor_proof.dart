//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/anchor_network.dart';
import 'package:lawvault_api/src/model/anchor_leaf_fields.dart';
import 'package:lawvault_api/src/model/anchor_status.dart';
import 'package:lawvault_api/src/model/merkle_step.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'public_anchor_proof.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PublicAnchorProof {
  /// Returns a new [PublicAnchorProof] instance.
  PublicAnchorProof({
    required this.batchId,

    required this.network,

    required this.status,

    required this.merkleRoot,

    required this.txHash,

    required this.chainId,

    required this.contract,

    required this.explorerUrl,

    required this.anchoredAt,

    required this.fields,

    required this.leaf,

    required this.proof,
  });

  @JsonKey(name: r'batchId', required: true, includeIfNull: false)
  final int batchId;

  @JsonKey(name: r'network', required: true, includeIfNull: false)
  final AnchorNetwork network;

  @JsonKey(name: r'status', required: true, includeIfNull: false)
  final AnchorStatus status;

  @JsonKey(name: r'merkleRoot', required: true, includeIfNull: false)
  final String merkleRoot;

  @JsonKey(name: r'txHash', required: true, includeIfNull: true)
  final String? txHash;

  @JsonKey(name: r'chainId', required: true, includeIfNull: true)
  final int? chainId;

  @JsonKey(name: r'contract', required: true, includeIfNull: true)
  final String? contract;

  @JsonKey(name: r'explorerUrl', required: true, includeIfNull: true)
  final String? explorerUrl;

  /// When the chain confirmed the batch.
  @JsonKey(name: r'anchoredAt', required: true, includeIfNull: true)
  final DateTime? anchoredAt;

  @JsonKey(name: r'fields', required: true, includeIfNull: false)
  final AnchorLeafFields fields;

  @JsonKey(name: r'leaf', required: true, includeIfNull: false)
  final String leaf;

  @JsonKey(name: r'proof', required: true, includeIfNull: false)
  final List<MerkleStep> proof;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PublicAnchorProof &&
          other.batchId == batchId &&
          other.network == network &&
          other.status == status &&
          other.merkleRoot == merkleRoot &&
          other.txHash == txHash &&
          other.chainId == chainId &&
          other.contract == contract &&
          other.explorerUrl == explorerUrl &&
          other.anchoredAt == anchoredAt &&
          other.fields == fields &&
          other.leaf == leaf &&
          other.proof == proof;

  @override
  int get hashCode =>
      batchId.hashCode +
      network.hashCode +
      status.hashCode +
      merkleRoot.hashCode +
      (txHash == null ? 0 : txHash.hashCode) +
      (chainId == null ? 0 : chainId.hashCode) +
      (contract == null ? 0 : contract.hashCode) +
      (explorerUrl == null ? 0 : explorerUrl.hashCode) +
      (anchoredAt == null ? 0 : anchoredAt.hashCode) +
      fields.hashCode +
      leaf.hashCode +
      proof.hashCode;

  factory PublicAnchorProof.fromJson(Map<String, dynamic> json) =>
      _$PublicAnchorProofFromJson(json);

  Map<String, dynamic> toJson() => _$PublicAnchorProofToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
