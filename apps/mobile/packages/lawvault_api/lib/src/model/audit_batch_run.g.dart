// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'audit_batch_run.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AuditBatchRunCWProxy {
  AuditBatchRun batches(List<AuditBatch> batches);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AuditBatchRun(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AuditBatchRun(...).copyWith(id: 12, name: "My name")
  /// ````
  AuditBatchRun call({List<AuditBatch> batches});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfAuditBatchRun.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfAuditBatchRun.copyWith.fieldName(...)`
class _$AuditBatchRunCWProxyImpl implements _$AuditBatchRunCWProxy {
  const _$AuditBatchRunCWProxyImpl(this._value);

  final AuditBatchRun _value;

  @override
  AuditBatchRun batches(List<AuditBatch> batches) => this(batches: batches);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AuditBatchRun(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AuditBatchRun(...).copyWith(id: 12, name: "My name")
  /// ````
  AuditBatchRun call({Object? batches = const $CopyWithPlaceholder()}) {
    return AuditBatchRun(
      batches: batches == const $CopyWithPlaceholder()
          ? _value.batches
          // ignore: cast_nullable_to_non_nullable
          : batches as List<AuditBatch>,
    );
  }
}

extension $AuditBatchRunCopyWith on AuditBatchRun {
  /// Returns a callable class that can be used as follows: `instanceOfAuditBatchRun.copyWith(...)` or like so:`instanceOfAuditBatchRun.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AuditBatchRunCWProxy get copyWith => _$AuditBatchRunCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AuditBatchRun _$AuditBatchRunFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AuditBatchRun', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['batches']);
      final val = AuditBatchRun(
        batches: $checkedConvert(
          'batches',
          (v) => (v as List<dynamic>)
              .map((e) => AuditBatch.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$AuditBatchRunToJson(AuditBatchRun instance) =>
    <String, dynamic>{
      'batches': instance.batches.map((e) => e.toJson()).toList(),
    };
