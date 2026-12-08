// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'public_anchor_proof.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PublicAnchorProofCWProxy {
  PublicAnchorProof batchId(int batchId);

  PublicAnchorProof network(AnchorNetwork network);

  PublicAnchorProof status(AnchorStatus status);

  PublicAnchorProof merkleRoot(String merkleRoot);

  PublicAnchorProof txHash(String? txHash);

  PublicAnchorProof chainId(int? chainId);

  PublicAnchorProof contract(String? contract);

  PublicAnchorProof explorerUrl(String? explorerUrl);

  PublicAnchorProof anchoredAt(DateTime? anchoredAt);

  PublicAnchorProof fields(AnchorLeafFields fields);

  PublicAnchorProof leaf(String leaf);

  PublicAnchorProof proof(List<MerkleStep> proof);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PublicAnchorProof(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PublicAnchorProof(...).copyWith(id: 12, name: "My name")
  /// ````
  PublicAnchorProof call({
    int batchId,
    AnchorNetwork network,
    AnchorStatus status,
    String merkleRoot,
    String? txHash,
    int? chainId,
    String? contract,
    String? explorerUrl,
    DateTime? anchoredAt,
    AnchorLeafFields fields,
    String leaf,
    List<MerkleStep> proof,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfPublicAnchorProof.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfPublicAnchorProof.copyWith.fieldName(...)`
class _$PublicAnchorProofCWProxyImpl implements _$PublicAnchorProofCWProxy {
  const _$PublicAnchorProofCWProxyImpl(this._value);

  final PublicAnchorProof _value;

  @override
  PublicAnchorProof batchId(int batchId) => this(batchId: batchId);

  @override
  PublicAnchorProof network(AnchorNetwork network) => this(network: network);

  @override
  PublicAnchorProof status(AnchorStatus status) => this(status: status);

  @override
  PublicAnchorProof merkleRoot(String merkleRoot) =>
      this(merkleRoot: merkleRoot);

  @override
  PublicAnchorProof txHash(String? txHash) => this(txHash: txHash);

  @override
  PublicAnchorProof chainId(int? chainId) => this(chainId: chainId);

  @override
  PublicAnchorProof contract(String? contract) => this(contract: contract);

  @override
  PublicAnchorProof explorerUrl(String? explorerUrl) =>
      this(explorerUrl: explorerUrl);

  @override
  PublicAnchorProof anchoredAt(DateTime? anchoredAt) =>
      this(anchoredAt: anchoredAt);

  @override
  PublicAnchorProof fields(AnchorLeafFields fields) => this(fields: fields);

  @override
  PublicAnchorProof leaf(String leaf) => this(leaf: leaf);

  @override
  PublicAnchorProof proof(List<MerkleStep> proof) => this(proof: proof);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PublicAnchorProof(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PublicAnchorProof(...).copyWith(id: 12, name: "My name")
  /// ````
  PublicAnchorProof call({
    Object? batchId = const $CopyWithPlaceholder(),
    Object? network = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? merkleRoot = const $CopyWithPlaceholder(),
    Object? txHash = const $CopyWithPlaceholder(),
    Object? chainId = const $CopyWithPlaceholder(),
    Object? contract = const $CopyWithPlaceholder(),
    Object? explorerUrl = const $CopyWithPlaceholder(),
    Object? anchoredAt = const $CopyWithPlaceholder(),
    Object? fields = const $CopyWithPlaceholder(),
    Object? leaf = const $CopyWithPlaceholder(),
    Object? proof = const $CopyWithPlaceholder(),
  }) {
    return PublicAnchorProof(
      batchId: batchId == const $CopyWithPlaceholder()
          ? _value.batchId
          // ignore: cast_nullable_to_non_nullable
          : batchId as int,
      network: network == const $CopyWithPlaceholder()
          ? _value.network
          // ignore: cast_nullable_to_non_nullable
          : network as AnchorNetwork,
      status: status == const $CopyWithPlaceholder()
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as AnchorStatus,
      merkleRoot: merkleRoot == const $CopyWithPlaceholder()
          ? _value.merkleRoot
          // ignore: cast_nullable_to_non_nullable
          : merkleRoot as String,
      txHash: txHash == const $CopyWithPlaceholder()
          ? _value.txHash
          // ignore: cast_nullable_to_non_nullable
          : txHash as String?,
      chainId: chainId == const $CopyWithPlaceholder()
          ? _value.chainId
          // ignore: cast_nullable_to_non_nullable
          : chainId as int?,
      contract: contract == const $CopyWithPlaceholder()
          ? _value.contract
          // ignore: cast_nullable_to_non_nullable
          : contract as String?,
      explorerUrl: explorerUrl == const $CopyWithPlaceholder()
          ? _value.explorerUrl
          // ignore: cast_nullable_to_non_nullable
          : explorerUrl as String?,
      anchoredAt: anchoredAt == const $CopyWithPlaceholder()
          ? _value.anchoredAt
          // ignore: cast_nullable_to_non_nullable
          : anchoredAt as DateTime?,
      fields: fields == const $CopyWithPlaceholder()
          ? _value.fields
          // ignore: cast_nullable_to_non_nullable
          : fields as AnchorLeafFields,
      leaf: leaf == const $CopyWithPlaceholder()
          ? _value.leaf
          // ignore: cast_nullable_to_non_nullable
          : leaf as String,
      proof: proof == const $CopyWithPlaceholder()
          ? _value.proof
          // ignore: cast_nullable_to_non_nullable
          : proof as List<MerkleStep>,
    );
  }
}

extension $PublicAnchorProofCopyWith on PublicAnchorProof {
  /// Returns a callable class that can be used as follows: `instanceOfPublicAnchorProof.copyWith(...)` or like so:`instanceOfPublicAnchorProof.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PublicAnchorProofCWProxy get copyWith =>
      _$PublicAnchorProofCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PublicAnchorProof _$PublicAnchorProofFromJson(Map<String, dynamic> json) =>
    $checkedCreate('PublicAnchorProof', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'batchId',
          'network',
          'status',
          'merkleRoot',
          'txHash',
          'chainId',
          'contract',
          'explorerUrl',
          'anchoredAt',
          'fields',
          'leaf',
          'proof',
        ],
      );
      final val = PublicAnchorProof(
        batchId: $checkedConvert('batchId', (v) => (v as num).toInt()),
        network: $checkedConvert(
          'network',
          (v) => $enumDecode(_$AnchorNetworkEnumMap, v),
        ),
        status: $checkedConvert(
          'status',
          (v) => $enumDecode(_$AnchorStatusEnumMap, v),
        ),
        merkleRoot: $checkedConvert('merkleRoot', (v) => v as String),
        txHash: $checkedConvert('txHash', (v) => v as String?),
        chainId: $checkedConvert('chainId', (v) => (v as num?)?.toInt()),
        contract: $checkedConvert('contract', (v) => v as String?),
        explorerUrl: $checkedConvert('explorerUrl', (v) => v as String?),
        anchoredAt: $checkedConvert(
          'anchoredAt',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
        fields: $checkedConvert(
          'fields',
          (v) => AnchorLeafFields.fromJson(v as Map<String, dynamic>),
        ),
        leaf: $checkedConvert('leaf', (v) => v as String),
        proof: $checkedConvert(
          'proof',
          (v) => (v as List<dynamic>)
              .map((e) => MerkleStep.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$PublicAnchorProofToJson(PublicAnchorProof instance) =>
    <String, dynamic>{
      'batchId': instance.batchId,
      'network': _$AnchorNetworkEnumMap[instance.network]!,
      'status': _$AnchorStatusEnumMap[instance.status]!,
      'merkleRoot': instance.merkleRoot,
      'txHash': instance.txHash,
      'chainId': instance.chainId,
      'contract': instance.contract,
      'explorerUrl': instance.explorerUrl,
      'anchoredAt': instance.anchoredAt?.toIso8601String(),
      'fields': instance.fields.toJson(),
      'leaf': instance.leaf,
      'proof': instance.proof.map((e) => e.toJson()).toList(),
    };

const _$AnchorNetworkEnumMap = {
  AnchorNetwork.POLYGON_AMOY: 'POLYGON_AMOY',
  AnchorNetwork.OTS: 'OTS',
  AnchorNetwork.NOOP: 'NOOP',
};

const _$AnchorStatusEnumMap = {
  AnchorStatus.PENDING: 'PENDING',
  AnchorStatus.SUBMITTED: 'SUBMITTED',
  AnchorStatus.CONFIRMED: 'CONFIRMED',
  AnchorStatus.RECORDING: 'RECORDING',
  AnchorStatus.RECORDED: 'RECORDED',
  AnchorStatus.FAILED: 'FAILED',
};
