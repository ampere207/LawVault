// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'alert_rules_run_result.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AlertRulesRunResultCWProxy {
  AlertRulesRunResult approvalsPending(int approvalsPending);

  AlertRulesRunResult transfersNotAccepted(int transfersNotAccepted);

  AlertRulesRunResult anchorFailures(int anchorFailures);

  AlertRulesRunResult ledgerRefusals(int ledgerRefusals);

  AlertRulesRunResult reconcile(AlertRulesRunResultReconcile? reconcile);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AlertRulesRunResult(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AlertRulesRunResult(...).copyWith(id: 12, name: "My name")
  /// ````
  AlertRulesRunResult call({
    int approvalsPending,
    int transfersNotAccepted,
    int anchorFailures,
    int ledgerRefusals,
    AlertRulesRunResultReconcile? reconcile,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfAlertRulesRunResult.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfAlertRulesRunResult.copyWith.fieldName(...)`
class _$AlertRulesRunResultCWProxyImpl implements _$AlertRulesRunResultCWProxy {
  const _$AlertRulesRunResultCWProxyImpl(this._value);

  final AlertRulesRunResult _value;

  @override
  AlertRulesRunResult approvalsPending(int approvalsPending) =>
      this(approvalsPending: approvalsPending);

  @override
  AlertRulesRunResult transfersNotAccepted(int transfersNotAccepted) =>
      this(transfersNotAccepted: transfersNotAccepted);

  @override
  AlertRulesRunResult anchorFailures(int anchorFailures) =>
      this(anchorFailures: anchorFailures);

  @override
  AlertRulesRunResult ledgerRefusals(int ledgerRefusals) =>
      this(ledgerRefusals: ledgerRefusals);

  @override
  AlertRulesRunResult reconcile(AlertRulesRunResultReconcile? reconcile) =>
      this(reconcile: reconcile);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AlertRulesRunResult(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AlertRulesRunResult(...).copyWith(id: 12, name: "My name")
  /// ````
  AlertRulesRunResult call({
    Object? approvalsPending = const $CopyWithPlaceholder(),
    Object? transfersNotAccepted = const $CopyWithPlaceholder(),
    Object? anchorFailures = const $CopyWithPlaceholder(),
    Object? ledgerRefusals = const $CopyWithPlaceholder(),
    Object? reconcile = const $CopyWithPlaceholder(),
  }) {
    return AlertRulesRunResult(
      approvalsPending: approvalsPending == const $CopyWithPlaceholder()
          ? _value.approvalsPending
          // ignore: cast_nullable_to_non_nullable
          : approvalsPending as int,
      transfersNotAccepted: transfersNotAccepted == const $CopyWithPlaceholder()
          ? _value.transfersNotAccepted
          // ignore: cast_nullable_to_non_nullable
          : transfersNotAccepted as int,
      anchorFailures: anchorFailures == const $CopyWithPlaceholder()
          ? _value.anchorFailures
          // ignore: cast_nullable_to_non_nullable
          : anchorFailures as int,
      ledgerRefusals: ledgerRefusals == const $CopyWithPlaceholder()
          ? _value.ledgerRefusals
          // ignore: cast_nullable_to_non_nullable
          : ledgerRefusals as int,
      reconcile: reconcile == const $CopyWithPlaceholder()
          ? _value.reconcile
          // ignore: cast_nullable_to_non_nullable
          : reconcile as AlertRulesRunResultReconcile?,
    );
  }
}

extension $AlertRulesRunResultCopyWith on AlertRulesRunResult {
  /// Returns a callable class that can be used as follows: `instanceOfAlertRulesRunResult.copyWith(...)` or like so:`instanceOfAlertRulesRunResult.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AlertRulesRunResultCWProxy get copyWith =>
      _$AlertRulesRunResultCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AlertRulesRunResult _$AlertRulesRunResultFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AlertRulesRunResult', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'approvalsPending',
          'transfersNotAccepted',
          'anchorFailures',
          'ledgerRefusals',
          'reconcile',
        ],
      );
      final val = AlertRulesRunResult(
        approvalsPending: $checkedConvert(
          'approvalsPending',
          (v) => (v as num).toInt(),
        ),
        transfersNotAccepted: $checkedConvert(
          'transfersNotAccepted',
          (v) => (v as num).toInt(),
        ),
        anchorFailures: $checkedConvert(
          'anchorFailures',
          (v) => (v as num).toInt(),
        ),
        ledgerRefusals: $checkedConvert(
          'ledgerRefusals',
          (v) => (v as num).toInt(),
        ),
        reconcile: $checkedConvert(
          'reconcile',
          (v) => v == null
              ? null
              : AlertRulesRunResultReconcile.fromJson(
                  v as Map<String, dynamic>,
                ),
        ),
      );
      return val;
    });

Map<String, dynamic> _$AlertRulesRunResultToJson(
  AlertRulesRunResult instance,
) => <String, dynamic>{
  'approvalsPending': instance.approvalsPending,
  'transfersNotAccepted': instance.transfersNotAccepted,
  'anchorFailures': instance.anchorFailures,
  'ledgerRefusals': instance.ledgerRefusals,
  'reconcile': instance.reconcile?.toJson(),
};
