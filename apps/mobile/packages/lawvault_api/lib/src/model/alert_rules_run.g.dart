// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'alert_rules_run.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AlertRulesRunCWProxy {
  AlertRulesRun reconcile(bool? reconcile);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AlertRulesRun(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AlertRulesRun(...).copyWith(id: 12, name: "My name")
  /// ````
  AlertRulesRun call({bool? reconcile});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfAlertRulesRun.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfAlertRulesRun.copyWith.fieldName(...)`
class _$AlertRulesRunCWProxyImpl implements _$AlertRulesRunCWProxy {
  const _$AlertRulesRunCWProxyImpl(this._value);

  final AlertRulesRun _value;

  @override
  AlertRulesRun reconcile(bool? reconcile) => this(reconcile: reconcile);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AlertRulesRun(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AlertRulesRun(...).copyWith(id: 12, name: "My name")
  /// ````
  AlertRulesRun call({Object? reconcile = const $CopyWithPlaceholder()}) {
    return AlertRulesRun(
      reconcile: reconcile == const $CopyWithPlaceholder()
          ? _value.reconcile
          // ignore: cast_nullable_to_non_nullable
          : reconcile as bool?,
    );
  }
}

extension $AlertRulesRunCopyWith on AlertRulesRun {
  /// Returns a callable class that can be used as follows: `instanceOfAlertRulesRun.copyWith(...)` or like so:`instanceOfAlertRulesRun.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AlertRulesRunCWProxy get copyWith => _$AlertRulesRunCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AlertRulesRun _$AlertRulesRunFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AlertRulesRun', json, ($checkedConvert) {
      final val = AlertRulesRun(
        reconcile: $checkedConvert('reconcile', (v) => v as bool? ?? false),
      );
      return val;
    });

Map<String, dynamic> _$AlertRulesRunToJson(AlertRulesRun instance) =>
    <String, dynamic>{'reconcile': ?instance.reconcile};
