// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'audit_batch_report.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AuditBatchReportCWProxy {
  AuditBatchReport batch(AuditBatch batch);

  AuditBatchReport eventsFound(int eventsFound);

  AuditBatchReport recomputedRoot(String? recomputedRoot);

  AuditBatchReport rootMatches(bool rootMatches);

  AuditBatchReport chain(AuditBatchReportChain chain);

  AuditBatchReport ledger(AuditBatchReportLedger ledger);

  AuditBatchReport valid(bool valid);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AuditBatchReport(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AuditBatchReport(...).copyWith(id: 12, name: "My name")
  /// ````
  AuditBatchReport call({
    AuditBatch batch,
    int eventsFound,
    String? recomputedRoot,
    bool rootMatches,
    AuditBatchReportChain chain,
    AuditBatchReportLedger ledger,
    bool valid,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfAuditBatchReport.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfAuditBatchReport.copyWith.fieldName(...)`
class _$AuditBatchReportCWProxyImpl implements _$AuditBatchReportCWProxy {
  const _$AuditBatchReportCWProxyImpl(this._value);

  final AuditBatchReport _value;

  @override
  AuditBatchReport batch(AuditBatch batch) => this(batch: batch);

  @override
  AuditBatchReport eventsFound(int eventsFound) =>
      this(eventsFound: eventsFound);

  @override
  AuditBatchReport recomputedRoot(String? recomputedRoot) =>
      this(recomputedRoot: recomputedRoot);

  @override
  AuditBatchReport rootMatches(bool rootMatches) =>
      this(rootMatches: rootMatches);

  @override
  AuditBatchReport chain(AuditBatchReportChain chain) => this(chain: chain);

  @override
  AuditBatchReport ledger(AuditBatchReportLedger ledger) =>
      this(ledger: ledger);

  @override
  AuditBatchReport valid(bool valid) => this(valid: valid);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AuditBatchReport(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AuditBatchReport(...).copyWith(id: 12, name: "My name")
  /// ````
  AuditBatchReport call({
    Object? batch = const $CopyWithPlaceholder(),
    Object? eventsFound = const $CopyWithPlaceholder(),
    Object? recomputedRoot = const $CopyWithPlaceholder(),
    Object? rootMatches = const $CopyWithPlaceholder(),
    Object? chain = const $CopyWithPlaceholder(),
    Object? ledger = const $CopyWithPlaceholder(),
    Object? valid = const $CopyWithPlaceholder(),
  }) {
    return AuditBatchReport(
      batch: batch == const $CopyWithPlaceholder()
          ? _value.batch
          // ignore: cast_nullable_to_non_nullable
          : batch as AuditBatch,
      eventsFound: eventsFound == const $CopyWithPlaceholder()
          ? _value.eventsFound
          // ignore: cast_nullable_to_non_nullable
          : eventsFound as int,
      recomputedRoot: recomputedRoot == const $CopyWithPlaceholder()
          ? _value.recomputedRoot
          // ignore: cast_nullable_to_non_nullable
          : recomputedRoot as String?,
      rootMatches: rootMatches == const $CopyWithPlaceholder()
          ? _value.rootMatches
          // ignore: cast_nullable_to_non_nullable
          : rootMatches as bool,
      chain: chain == const $CopyWithPlaceholder()
          ? _value.chain
          // ignore: cast_nullable_to_non_nullable
          : chain as AuditBatchReportChain,
      ledger: ledger == const $CopyWithPlaceholder()
          ? _value.ledger
          // ignore: cast_nullable_to_non_nullable
          : ledger as AuditBatchReportLedger,
      valid: valid == const $CopyWithPlaceholder()
          ? _value.valid
          // ignore: cast_nullable_to_non_nullable
          : valid as bool,
    );
  }
}

extension $AuditBatchReportCopyWith on AuditBatchReport {
  /// Returns a callable class that can be used as follows: `instanceOfAuditBatchReport.copyWith(...)` or like so:`instanceOfAuditBatchReport.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AuditBatchReportCWProxy get copyWith => _$AuditBatchReportCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AuditBatchReport _$AuditBatchReportFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AuditBatchReport', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'batch',
          'eventsFound',
          'recomputedRoot',
          'rootMatches',
          'chain',
          'ledger',
          'valid',
        ],
      );
      final val = AuditBatchReport(
        batch: $checkedConvert(
          'batch',
          (v) => AuditBatch.fromJson(v as Map<String, dynamic>),
        ),
        eventsFound: $checkedConvert('eventsFound', (v) => (v as num).toInt()),
        recomputedRoot: $checkedConvert('recomputedRoot', (v) => v as String?),
        rootMatches: $checkedConvert('rootMatches', (v) => v as bool),
        chain: $checkedConvert(
          'chain',
          (v) => AuditBatchReportChain.fromJson(v as Map<String, dynamic>),
        ),
        ledger: $checkedConvert(
          'ledger',
          (v) => AuditBatchReportLedger.fromJson(v as Map<String, dynamic>),
        ),
        valid: $checkedConvert('valid', (v) => v as bool),
      );
      return val;
    });

Map<String, dynamic> _$AuditBatchReportToJson(AuditBatchReport instance) =>
    <String, dynamic>{
      'batch': instance.batch.toJson(),
      'eventsFound': instance.eventsFound,
      'recomputedRoot': instance.recomputedRoot,
      'rootMatches': instance.rootMatches,
      'chain': instance.chain.toJson(),
      'ledger': instance.ledger.toJson(),
      'valid': instance.valid,
    };
