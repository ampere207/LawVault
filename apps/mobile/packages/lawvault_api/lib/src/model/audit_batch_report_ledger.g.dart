// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'audit_batch_report_ledger.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AuditBatchReportLedgerCWProxy {
  AuditBatchReportLedger state(AuditBatchReportLedgerStateEnum state);

  AuditBatchReportLedger merkleRoot(String? merkleRoot);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AuditBatchReportLedger(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AuditBatchReportLedger(...).copyWith(id: 12, name: "My name")
  /// ````
  AuditBatchReportLedger call({
    AuditBatchReportLedgerStateEnum state,
    String? merkleRoot,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfAuditBatchReportLedger.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfAuditBatchReportLedger.copyWith.fieldName(...)`
class _$AuditBatchReportLedgerCWProxyImpl
    implements _$AuditBatchReportLedgerCWProxy {
  const _$AuditBatchReportLedgerCWProxyImpl(this._value);

  final AuditBatchReportLedger _value;

  @override
  AuditBatchReportLedger state(AuditBatchReportLedgerStateEnum state) =>
      this(state: state);

  @override
  AuditBatchReportLedger merkleRoot(String? merkleRoot) =>
      this(merkleRoot: merkleRoot);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AuditBatchReportLedger(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AuditBatchReportLedger(...).copyWith(id: 12, name: "My name")
  /// ````
  AuditBatchReportLedger call({
    Object? state = const $CopyWithPlaceholder(),
    Object? merkleRoot = const $CopyWithPlaceholder(),
  }) {
    return AuditBatchReportLedger(
      state: state == const $CopyWithPlaceholder()
          ? _value.state
          // ignore: cast_nullable_to_non_nullable
          : state as AuditBatchReportLedgerStateEnum,
      merkleRoot: merkleRoot == const $CopyWithPlaceholder()
          ? _value.merkleRoot
          // ignore: cast_nullable_to_non_nullable
          : merkleRoot as String?,
    );
  }
}

extension $AuditBatchReportLedgerCopyWith on AuditBatchReportLedger {
  /// Returns a callable class that can be used as follows: `instanceOfAuditBatchReportLedger.copyWith(...)` or like so:`instanceOfAuditBatchReportLedger.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AuditBatchReportLedgerCWProxy get copyWith =>
      _$AuditBatchReportLedgerCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AuditBatchReportLedger _$AuditBatchReportLedgerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AuditBatchReportLedger', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['state', 'merkleRoot']);
  final val = AuditBatchReportLedger(
    state: $checkedConvert(
      'state',
      (v) => $enumDecode(_$AuditBatchReportLedgerStateEnumEnumMap, v),
    ),
    merkleRoot: $checkedConvert('merkleRoot', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$AuditBatchReportLedgerToJson(
  AuditBatchReportLedger instance,
) => <String, dynamic>{
  'state': _$AuditBatchReportLedgerStateEnumEnumMap[instance.state]!,
  'merkleRoot': instance.merkleRoot,
};

const _$AuditBatchReportLedgerStateEnumEnumMap = {
  AuditBatchReportLedgerStateEnum.MATCHES: 'MATCHES',
  AuditBatchReportLedgerStateEnum.DIFFERS: 'DIFFERS',
  AuditBatchReportLedgerStateEnum.NOT_RECORDED: 'NOT_RECORDED',
  AuditBatchReportLedgerStateEnum.UNAVAILABLE: 'UNAVAILABLE',
};
