// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'approval_can.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ApprovalCanCWProxy {
  ApprovalCan decide(bool decide);

  ApprovalCan cancel(bool cancel);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ApprovalCan(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ApprovalCan(...).copyWith(id: 12, name: "My name")
  /// ````
  ApprovalCan call({bool decide, bool cancel});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfApprovalCan.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfApprovalCan.copyWith.fieldName(...)`
class _$ApprovalCanCWProxyImpl implements _$ApprovalCanCWProxy {
  const _$ApprovalCanCWProxyImpl(this._value);

  final ApprovalCan _value;

  @override
  ApprovalCan decide(bool decide) => this(decide: decide);

  @override
  ApprovalCan cancel(bool cancel) => this(cancel: cancel);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ApprovalCan(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ApprovalCan(...).copyWith(id: 12, name: "My name")
  /// ````
  ApprovalCan call({
    Object? decide = const $CopyWithPlaceholder(),
    Object? cancel = const $CopyWithPlaceholder(),
  }) {
    return ApprovalCan(
      decide: decide == const $CopyWithPlaceholder()
          ? _value.decide
          // ignore: cast_nullable_to_non_nullable
          : decide as bool,
      cancel: cancel == const $CopyWithPlaceholder()
          ? _value.cancel
          // ignore: cast_nullable_to_non_nullable
          : cancel as bool,
    );
  }
}

extension $ApprovalCanCopyWith on ApprovalCan {
  /// Returns a callable class that can be used as follows: `instanceOfApprovalCan.copyWith(...)` or like so:`instanceOfApprovalCan.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ApprovalCanCWProxy get copyWith => _$ApprovalCanCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ApprovalCan _$ApprovalCanFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ApprovalCan', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['decide', 'cancel']);
      final val = ApprovalCan(
        decide: $checkedConvert('decide', (v) => v as bool),
        cancel: $checkedConvert('cancel', (v) => v as bool),
      );
      return val;
    });

Map<String, dynamic> _$ApprovalCanToJson(ApprovalCan instance) =>
    <String, dynamic>{'decide': instance.decide, 'cancel': instance.cancel};
