// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'audit_batch_report_chain.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AuditBatchReportChainCWProxy {
  AuditBatchReportChain valid(bool valid);

  AuditBatchReportChain firstBrokenSeq(String? firstBrokenSeq);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AuditBatchReportChain(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AuditBatchReportChain(...).copyWith(id: 12, name: "My name")
  /// ````
  AuditBatchReportChain call({bool valid, String? firstBrokenSeq});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfAuditBatchReportChain.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfAuditBatchReportChain.copyWith.fieldName(...)`
class _$AuditBatchReportChainCWProxyImpl
    implements _$AuditBatchReportChainCWProxy {
  const _$AuditBatchReportChainCWProxyImpl(this._value);

  final AuditBatchReportChain _value;

  @override
  AuditBatchReportChain valid(bool valid) => this(valid: valid);

  @override
  AuditBatchReportChain firstBrokenSeq(String? firstBrokenSeq) =>
      this(firstBrokenSeq: firstBrokenSeq);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AuditBatchReportChain(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AuditBatchReportChain(...).copyWith(id: 12, name: "My name")
  /// ````
  AuditBatchReportChain call({
    Object? valid = const $CopyWithPlaceholder(),
    Object? firstBrokenSeq = const $CopyWithPlaceholder(),
  }) {
    return AuditBatchReportChain(
      valid: valid == const $CopyWithPlaceholder()
          ? _value.valid
          // ignore: cast_nullable_to_non_nullable
          : valid as bool,
      firstBrokenSeq: firstBrokenSeq == const $CopyWithPlaceholder()
          ? _value.firstBrokenSeq
          // ignore: cast_nullable_to_non_nullable
          : firstBrokenSeq as String?,
    );
  }
}

extension $AuditBatchReportChainCopyWith on AuditBatchReportChain {
  /// Returns a callable class that can be used as follows: `instanceOfAuditBatchReportChain.copyWith(...)` or like so:`instanceOfAuditBatchReportChain.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AuditBatchReportChainCWProxy get copyWith =>
      _$AuditBatchReportChainCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AuditBatchReportChain _$AuditBatchReportChainFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AuditBatchReportChain', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['valid', 'firstBrokenSeq']);
  final val = AuditBatchReportChain(
    valid: $checkedConvert('valid', (v) => v as bool),
    firstBrokenSeq: $checkedConvert('firstBrokenSeq', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$AuditBatchReportChainToJson(
  AuditBatchReportChain instance,
) => <String, dynamic>{
  'valid': instance.valid,
  'firstBrokenSeq': instance.firstBrokenSeq,
};
