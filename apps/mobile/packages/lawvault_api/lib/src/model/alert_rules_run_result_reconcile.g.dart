// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'alert_rules_run_result_reconcile.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AlertRulesRunResultReconcileCWProxy {
  AlertRulesRunResultReconcile checked(int checked);

  AlertRulesRunResultReconcile diverged(int diverged);

  AlertRulesRunResultReconcile unavailable(bool unavailable);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AlertRulesRunResultReconcile(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AlertRulesRunResultReconcile(...).copyWith(id: 12, name: "My name")
  /// ````
  AlertRulesRunResultReconcile call({
    int checked,
    int diverged,
    bool unavailable,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfAlertRulesRunResultReconcile.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfAlertRulesRunResultReconcile.copyWith.fieldName(...)`
class _$AlertRulesRunResultReconcileCWProxyImpl
    implements _$AlertRulesRunResultReconcileCWProxy {
  const _$AlertRulesRunResultReconcileCWProxyImpl(this._value);

  final AlertRulesRunResultReconcile _value;

  @override
  AlertRulesRunResultReconcile checked(int checked) => this(checked: checked);

  @override
  AlertRulesRunResultReconcile diverged(int diverged) =>
      this(diverged: diverged);

  @override
  AlertRulesRunResultReconcile unavailable(bool unavailable) =>
      this(unavailable: unavailable);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AlertRulesRunResultReconcile(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AlertRulesRunResultReconcile(...).copyWith(id: 12, name: "My name")
  /// ````
  AlertRulesRunResultReconcile call({
    Object? checked = const $CopyWithPlaceholder(),
    Object? diverged = const $CopyWithPlaceholder(),
    Object? unavailable = const $CopyWithPlaceholder(),
  }) {
    return AlertRulesRunResultReconcile(
      checked: checked == const $CopyWithPlaceholder()
          ? _value.checked
          // ignore: cast_nullable_to_non_nullable
          : checked as int,
      diverged: diverged == const $CopyWithPlaceholder()
          ? _value.diverged
          // ignore: cast_nullable_to_non_nullable
          : diverged as int,
      unavailable: unavailable == const $CopyWithPlaceholder()
          ? _value.unavailable
          // ignore: cast_nullable_to_non_nullable
          : unavailable as bool,
    );
  }
}

extension $AlertRulesRunResultReconcileCopyWith
    on AlertRulesRunResultReconcile {
  /// Returns a callable class that can be used as follows: `instanceOfAlertRulesRunResultReconcile.copyWith(...)` or like so:`instanceOfAlertRulesRunResultReconcile.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AlertRulesRunResultReconcileCWProxy get copyWith =>
      _$AlertRulesRunResultReconcileCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AlertRulesRunResultReconcile _$AlertRulesRunResultReconcileFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AlertRulesRunResultReconcile', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['checked', 'diverged', 'unavailable']);
  final val = AlertRulesRunResultReconcile(
    checked: $checkedConvert('checked', (v) => (v as num).toInt()),
    diverged: $checkedConvert('diverged', (v) => (v as num).toInt()),
    unavailable: $checkedConvert('unavailable', (v) => v as bool),
  );
  return val;
});

Map<String, dynamic> _$AlertRulesRunResultReconcileToJson(
  AlertRulesRunResultReconcile instance,
) => <String, dynamic>{
  'checked': instance.checked,
  'diverged': instance.diverged,
  'unavailable': instance.unavailable,
};
