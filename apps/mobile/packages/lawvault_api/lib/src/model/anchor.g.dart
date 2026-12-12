// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'anchor.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AnchorCWProxy {
  Anchor id(String id);

  Anchor batchId(int batchId);

  Anchor merkleRoot(String merkleRoot);

  Anchor eventCount(int eventCount);

  Anchor fromBlock(int fromBlock);

  Anchor toBlock(int toBlock);

  Anchor network(AnchorNetwork network);

  Anchor status(AnchorStatus status);

  Anchor txHash(String? txHash);

  Anchor chainId(int? chainId);

  Anchor contract(String? contract);

  Anchor chainBlockNumber(int? chainBlockNumber);

  Anchor explorerUrl(String? explorerUrl);

  Anchor ots(AnchorOts? ots);

  Anchor leafKinds(AnchorLeafKinds? leafKinds);

  Anchor attempts(int attempts);

  Anchor lastError(String? lastError);

  Anchor ledgerTxId(String? ledgerTxId);

  Anchor createdAt(DateTime createdAt);

  Anchor submittedAt(DateTime? submittedAt);

  Anchor confirmedAt(DateTime? confirmedAt);

  Anchor recordedAt(DateTime? recordedAt);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Anchor(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Anchor(...).copyWith(id: 12, name: "My name")
  /// ````
  Anchor call({
    String id,
    int batchId,
    String merkleRoot,
    int eventCount,
    int fromBlock,
    int toBlock,
    AnchorNetwork network,
    AnchorStatus status,
    String? txHash,
    int? chainId,
    String? contract,
    int? chainBlockNumber,
    String? explorerUrl,
    AnchorOts? ots,
    AnchorLeafKinds? leafKinds,
    int attempts,
    String? lastError,
    String? ledgerTxId,
    DateTime createdAt,
    DateTime? submittedAt,
    DateTime? confirmedAt,
    DateTime? recordedAt,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfAnchor.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfAnchor.copyWith.fieldName(...)`
class _$AnchorCWProxyImpl implements _$AnchorCWProxy {
  const _$AnchorCWProxyImpl(this._value);

  final Anchor _value;

  @override
  Anchor id(String id) => this(id: id);

  @override
  Anchor batchId(int batchId) => this(batchId: batchId);

  @override
  Anchor merkleRoot(String merkleRoot) => this(merkleRoot: merkleRoot);

  @override
  Anchor eventCount(int eventCount) => this(eventCount: eventCount);

  @override
  Anchor fromBlock(int fromBlock) => this(fromBlock: fromBlock);

  @override
  Anchor toBlock(int toBlock) => this(toBlock: toBlock);

  @override
  Anchor network(AnchorNetwork network) => this(network: network);

  @override
  Anchor status(AnchorStatus status) => this(status: status);

  @override
  Anchor txHash(String? txHash) => this(txHash: txHash);

  @override
  Anchor chainId(int? chainId) => this(chainId: chainId);

  @override
  Anchor contract(String? contract) => this(contract: contract);

  @override
  Anchor chainBlockNumber(int? chainBlockNumber) =>
      this(chainBlockNumber: chainBlockNumber);

  @override
  Anchor explorerUrl(String? explorerUrl) => this(explorerUrl: explorerUrl);

  @override
  Anchor ots(AnchorOts? ots) => this(ots: ots);

  @override
  Anchor leafKinds(AnchorLeafKinds? leafKinds) => this(leafKinds: leafKinds);

  @override
  Anchor attempts(int attempts) => this(attempts: attempts);

  @override
  Anchor lastError(String? lastError) => this(lastError: lastError);

  @override
  Anchor ledgerTxId(String? ledgerTxId) => this(ledgerTxId: ledgerTxId);

  @override
  Anchor createdAt(DateTime createdAt) => this(createdAt: createdAt);

  @override
  Anchor submittedAt(DateTime? submittedAt) => this(submittedAt: submittedAt);

  @override
  Anchor confirmedAt(DateTime? confirmedAt) => this(confirmedAt: confirmedAt);

  @override
  Anchor recordedAt(DateTime? recordedAt) => this(recordedAt: recordedAt);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Anchor(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Anchor(...).copyWith(id: 12, name: "My name")
  /// ````
  Anchor call({
    Object? id = const $CopyWithPlaceholder(),
    Object? batchId = const $CopyWithPlaceholder(),
    Object? merkleRoot = const $CopyWithPlaceholder(),
    Object? eventCount = const $CopyWithPlaceholder(),
    Object? fromBlock = const $CopyWithPlaceholder(),
    Object? toBlock = const $CopyWithPlaceholder(),
    Object? network = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? txHash = const $CopyWithPlaceholder(),
    Object? chainId = const $CopyWithPlaceholder(),
    Object? contract = const $CopyWithPlaceholder(),
    Object? chainBlockNumber = const $CopyWithPlaceholder(),
    Object? explorerUrl = const $CopyWithPlaceholder(),
    Object? ots = const $CopyWithPlaceholder(),
    Object? leafKinds = const $CopyWithPlaceholder(),
    Object? attempts = const $CopyWithPlaceholder(),
    Object? lastError = const $CopyWithPlaceholder(),
    Object? ledgerTxId = const $CopyWithPlaceholder(),
    Object? createdAt = const $CopyWithPlaceholder(),
    Object? submittedAt = const $CopyWithPlaceholder(),
    Object? confirmedAt = const $CopyWithPlaceholder(),
    Object? recordedAt = const $CopyWithPlaceholder(),
  }) {
    return Anchor(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      batchId: batchId == const $CopyWithPlaceholder()
          ? _value.batchId
          // ignore: cast_nullable_to_non_nullable
          : batchId as int,
      merkleRoot: merkleRoot == const $CopyWithPlaceholder()
          ? _value.merkleRoot
          // ignore: cast_nullable_to_non_nullable
          : merkleRoot as String,
      eventCount: eventCount == const $CopyWithPlaceholder()
          ? _value.eventCount
          // ignore: cast_nullable_to_non_nullable
          : eventCount as int,
      fromBlock: fromBlock == const $CopyWithPlaceholder()
          ? _value.fromBlock
          // ignore: cast_nullable_to_non_nullable
          : fromBlock as int,
      toBlock: toBlock == const $CopyWithPlaceholder()
          ? _value.toBlock
          // ignore: cast_nullable_to_non_nullable
          : toBlock as int,
      network: network == const $CopyWithPlaceholder()
          ? _value.network
          // ignore: cast_nullable_to_non_nullable
          : network as AnchorNetwork,
      status: status == const $CopyWithPlaceholder()
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as AnchorStatus,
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
      chainBlockNumber: chainBlockNumber == const $CopyWithPlaceholder()
          ? _value.chainBlockNumber
          // ignore: cast_nullable_to_non_nullable
          : chainBlockNumber as int?,
      explorerUrl: explorerUrl == const $CopyWithPlaceholder()
          ? _value.explorerUrl
          // ignore: cast_nullable_to_non_nullable
          : explorerUrl as String?,
      ots: ots == const $CopyWithPlaceholder()
          ? _value.ots
          // ignore: cast_nullable_to_non_nullable
          : ots as AnchorOts?,
      leafKinds: leafKinds == const $CopyWithPlaceholder()
          ? _value.leafKinds
          // ignore: cast_nullable_to_non_nullable
          : leafKinds as AnchorLeafKinds?,
      attempts: attempts == const $CopyWithPlaceholder()
          ? _value.attempts
          // ignore: cast_nullable_to_non_nullable
          : attempts as int,
      lastError: lastError == const $CopyWithPlaceholder()
          ? _value.lastError
          // ignore: cast_nullable_to_non_nullable
          : lastError as String?,
      ledgerTxId: ledgerTxId == const $CopyWithPlaceholder()
          ? _value.ledgerTxId
          // ignore: cast_nullable_to_non_nullable
          : ledgerTxId as String?,
      createdAt: createdAt == const $CopyWithPlaceholder()
          ? _value.createdAt
          // ignore: cast_nullable_to_non_nullable
          : createdAt as DateTime,
      submittedAt: submittedAt == const $CopyWithPlaceholder()
          ? _value.submittedAt
          // ignore: cast_nullable_to_non_nullable
          : submittedAt as DateTime?,
      confirmedAt: confirmedAt == const $CopyWithPlaceholder()
          ? _value.confirmedAt
          // ignore: cast_nullable_to_non_nullable
          : confirmedAt as DateTime?,
      recordedAt: recordedAt == const $CopyWithPlaceholder()
          ? _value.recordedAt
          // ignore: cast_nullable_to_non_nullable
          : recordedAt as DateTime?,
    );
  }
}

extension $AnchorCopyWith on Anchor {
  /// Returns a callable class that can be used as follows: `instanceOfAnchor.copyWith(...)` or like so:`instanceOfAnchor.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AnchorCWProxy get copyWith => _$AnchorCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Anchor _$AnchorFromJson(Map<String, dynamic> json) =>
    $checkedCreate('Anchor', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'batchId',
          'merkleRoot',
          'eventCount',
          'fromBlock',
          'toBlock',
          'network',
          'status',
          'txHash',
          'chainId',
          'contract',
          'chainBlockNumber',
          'explorerUrl',
          'ots',
          'leafKinds',
          'attempts',
          'lastError',
          'ledgerTxId',
          'createdAt',
          'submittedAt',
          'confirmedAt',
          'recordedAt',
        ],
      );
      final val = Anchor(
        id: $checkedConvert('id', (v) => v as String),
        batchId: $checkedConvert('batchId', (v) => (v as num).toInt()),
        merkleRoot: $checkedConvert('merkleRoot', (v) => v as String),
        eventCount: $checkedConvert('eventCount', (v) => (v as num).toInt()),
        fromBlock: $checkedConvert('fromBlock', (v) => (v as num).toInt()),
        toBlock: $checkedConvert('toBlock', (v) => (v as num).toInt()),
        network: $checkedConvert(
          'network',
          (v) => $enumDecode(_$AnchorNetworkEnumMap, v),
        ),
        status: $checkedConvert(
          'status',
          (v) => $enumDecode(_$AnchorStatusEnumMap, v),
        ),
        txHash: $checkedConvert('txHash', (v) => v as String?),
        chainId: $checkedConvert('chainId', (v) => (v as num?)?.toInt()),
        contract: $checkedConvert('contract', (v) => v as String?),
        chainBlockNumber: $checkedConvert(
          'chainBlockNumber',
          (v) => (v as num?)?.toInt(),
        ),
        explorerUrl: $checkedConvert('explorerUrl', (v) => v as String?),
        ots: $checkedConvert(
          'ots',
          (v) =>
              v == null ? null : AnchorOts.fromJson(v as Map<String, dynamic>),
        ),
        leafKinds: $checkedConvert(
          'leafKinds',
          (v) => v == null
              ? null
              : AnchorLeafKinds.fromJson(v as Map<String, dynamic>),
        ),
        attempts: $checkedConvert('attempts', (v) => (v as num).toInt()),
        lastError: $checkedConvert('lastError', (v) => v as String?),
        ledgerTxId: $checkedConvert('ledgerTxId', (v) => v as String?),
        createdAt: $checkedConvert(
          'createdAt',
          (v) => DateTime.parse(v as String),
        ),
        submittedAt: $checkedConvert(
          'submittedAt',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
        confirmedAt: $checkedConvert(
          'confirmedAt',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
        recordedAt: $checkedConvert(
          'recordedAt',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
      );
      return val;
    });

Map<String, dynamic> _$AnchorToJson(Anchor instance) => <String, dynamic>{
  'id': instance.id,
  'batchId': instance.batchId,
  'merkleRoot': instance.merkleRoot,
  'eventCount': instance.eventCount,
  'fromBlock': instance.fromBlock,
  'toBlock': instance.toBlock,
  'network': _$AnchorNetworkEnumMap[instance.network]!,
  'status': _$AnchorStatusEnumMap[instance.status]!,
  'txHash': instance.txHash,
  'chainId': instance.chainId,
  'contract': instance.contract,
  'chainBlockNumber': instance.chainBlockNumber,
  'explorerUrl': instance.explorerUrl,
  'ots': instance.ots?.toJson(),
  'leafKinds': instance.leafKinds?.toJson(),
  'attempts': instance.attempts,
  'lastError': instance.lastError,
  'ledgerTxId': instance.ledgerTxId,
  'createdAt': instance.createdAt.toIso8601String(),
  'submittedAt': instance.submittedAt?.toIso8601String(),
  'confirmedAt': instance.confirmedAt?.toIso8601String(),
  'recordedAt': instance.recordedAt?.toIso8601String(),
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
