// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'audit_batch.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AuditBatchCWProxy {
  AuditBatch id(String id);

  AuditBatch number(int number);

  AuditBatch fromSeq(String fromSeq);

  AuditBatch toSeq(String toSeq);

  AuditBatch eventCount(int eventCount);

  AuditBatch merkleRoot(String merkleRoot);

  AuditBatch status(AuditBatchStatusEnum status);

  AuditBatch ledgerTxId(String? ledgerTxId);

  AuditBatch lastError(String? lastError);

  AuditBatch createdAt(DateTime createdAt);

  AuditBatch recordedAt(DateTime? recordedAt);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AuditBatch(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AuditBatch(...).copyWith(id: 12, name: "My name")
  /// ````
  AuditBatch call({
    String id,
    int number,
    String fromSeq,
    String toSeq,
    int eventCount,
    String merkleRoot,
    AuditBatchStatusEnum status,
    String? ledgerTxId,
    String? lastError,
    DateTime createdAt,
    DateTime? recordedAt,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfAuditBatch.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfAuditBatch.copyWith.fieldName(...)`
class _$AuditBatchCWProxyImpl implements _$AuditBatchCWProxy {
  const _$AuditBatchCWProxyImpl(this._value);

  final AuditBatch _value;

  @override
  AuditBatch id(String id) => this(id: id);

  @override
  AuditBatch number(int number) => this(number: number);

  @override
  AuditBatch fromSeq(String fromSeq) => this(fromSeq: fromSeq);

  @override
  AuditBatch toSeq(String toSeq) => this(toSeq: toSeq);

  @override
  AuditBatch eventCount(int eventCount) => this(eventCount: eventCount);

  @override
  AuditBatch merkleRoot(String merkleRoot) => this(merkleRoot: merkleRoot);

  @override
  AuditBatch status(AuditBatchStatusEnum status) => this(status: status);

  @override
  AuditBatch ledgerTxId(String? ledgerTxId) => this(ledgerTxId: ledgerTxId);

  @override
  AuditBatch lastError(String? lastError) => this(lastError: lastError);

  @override
  AuditBatch createdAt(DateTime createdAt) => this(createdAt: createdAt);

  @override
  AuditBatch recordedAt(DateTime? recordedAt) => this(recordedAt: recordedAt);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AuditBatch(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AuditBatch(...).copyWith(id: 12, name: "My name")
  /// ````
  AuditBatch call({
    Object? id = const $CopyWithPlaceholder(),
    Object? number = const $CopyWithPlaceholder(),
    Object? fromSeq = const $CopyWithPlaceholder(),
    Object? toSeq = const $CopyWithPlaceholder(),
    Object? eventCount = const $CopyWithPlaceholder(),
    Object? merkleRoot = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? ledgerTxId = const $CopyWithPlaceholder(),
    Object? lastError = const $CopyWithPlaceholder(),
    Object? createdAt = const $CopyWithPlaceholder(),
    Object? recordedAt = const $CopyWithPlaceholder(),
  }) {
    return AuditBatch(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      number: number == const $CopyWithPlaceholder()
          ? _value.number
          // ignore: cast_nullable_to_non_nullable
          : number as int,
      fromSeq: fromSeq == const $CopyWithPlaceholder()
          ? _value.fromSeq
          // ignore: cast_nullable_to_non_nullable
          : fromSeq as String,
      toSeq: toSeq == const $CopyWithPlaceholder()
          ? _value.toSeq
          // ignore: cast_nullable_to_non_nullable
          : toSeq as String,
      eventCount: eventCount == const $CopyWithPlaceholder()
          ? _value.eventCount
          // ignore: cast_nullable_to_non_nullable
          : eventCount as int,
      merkleRoot: merkleRoot == const $CopyWithPlaceholder()
          ? _value.merkleRoot
          // ignore: cast_nullable_to_non_nullable
          : merkleRoot as String,
      status: status == const $CopyWithPlaceholder()
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as AuditBatchStatusEnum,
      ledgerTxId: ledgerTxId == const $CopyWithPlaceholder()
          ? _value.ledgerTxId
          // ignore: cast_nullable_to_non_nullable
          : ledgerTxId as String?,
      lastError: lastError == const $CopyWithPlaceholder()
          ? _value.lastError
          // ignore: cast_nullable_to_non_nullable
          : lastError as String?,
      createdAt: createdAt == const $CopyWithPlaceholder()
          ? _value.createdAt
          // ignore: cast_nullable_to_non_nullable
          : createdAt as DateTime,
      recordedAt: recordedAt == const $CopyWithPlaceholder()
          ? _value.recordedAt
          // ignore: cast_nullable_to_non_nullable
          : recordedAt as DateTime?,
    );
  }
}

extension $AuditBatchCopyWith on AuditBatch {
  /// Returns a callable class that can be used as follows: `instanceOfAuditBatch.copyWith(...)` or like so:`instanceOfAuditBatch.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AuditBatchCWProxy get copyWith => _$AuditBatchCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AuditBatch _$AuditBatchFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AuditBatch', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'number',
          'fromSeq',
          'toSeq',
          'eventCount',
          'merkleRoot',
          'status',
          'ledgerTxId',
          'lastError',
          'createdAt',
          'recordedAt',
        ],
      );
      final val = AuditBatch(
        id: $checkedConvert('id', (v) => v as String),
        number: $checkedConvert('number', (v) => (v as num).toInt()),
        fromSeq: $checkedConvert('fromSeq', (v) => v as String),
        toSeq: $checkedConvert('toSeq', (v) => v as String),
        eventCount: $checkedConvert('eventCount', (v) => (v as num).toInt()),
        merkleRoot: $checkedConvert('merkleRoot', (v) => v as String),
        status: $checkedConvert(
          'status',
          (v) => $enumDecode(_$AuditBatchStatusEnumEnumMap, v),
        ),
        ledgerTxId: $checkedConvert('ledgerTxId', (v) => v as String?),
        lastError: $checkedConvert('lastError', (v) => v as String?),
        createdAt: $checkedConvert(
          'createdAt',
          (v) => DateTime.parse(v as String),
        ),
        recordedAt: $checkedConvert(
          'recordedAt',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
      );
      return val;
    });

Map<String, dynamic> _$AuditBatchToJson(AuditBatch instance) =>
    <String, dynamic>{
      'id': instance.id,
      'number': instance.number,
      'fromSeq': instance.fromSeq,
      'toSeq': instance.toSeq,
      'eventCount': instance.eventCount,
      'merkleRoot': instance.merkleRoot,
      'status': _$AuditBatchStatusEnumEnumMap[instance.status]!,
      'ledgerTxId': instance.ledgerTxId,
      'lastError': instance.lastError,
      'createdAt': instance.createdAt.toIso8601String(),
      'recordedAt': instance.recordedAt?.toIso8601String(),
    };

const _$AuditBatchStatusEnumEnumMap = {
  AuditBatchStatusEnum.RECORDING: 'RECORDING',
  AuditBatchStatusEnum.RECORDED: 'RECORDED',
  AuditBatchStatusEnum.FAILED: 'FAILED',
};
