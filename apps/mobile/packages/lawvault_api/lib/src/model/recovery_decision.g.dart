// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recovery_decision.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RecoveryDecisionCWProxy {
  RecoveryDecision note(String? note);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RecoveryDecision(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RecoveryDecision(...).copyWith(id: 12, name: "My name")
  /// ````
  RecoveryDecision call({String? note});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRecoveryDecision.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRecoveryDecision.copyWith.fieldName(...)`
class _$RecoveryDecisionCWProxyImpl implements _$RecoveryDecisionCWProxy {
  const _$RecoveryDecisionCWProxyImpl(this._value);

  final RecoveryDecision _value;

  @override
  RecoveryDecision note(String? note) => this(note: note);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RecoveryDecision(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RecoveryDecision(...).copyWith(id: 12, name: "My name")
  /// ````
  RecoveryDecision call({Object? note = const $CopyWithPlaceholder()}) {
    return RecoveryDecision(
      note: note == const $CopyWithPlaceholder()
          ? _value.note
          // ignore: cast_nullable_to_non_nullable
          : note as String?,
    );
  }
}

extension $RecoveryDecisionCopyWith on RecoveryDecision {
  /// Returns a callable class that can be used as follows: `instanceOfRecoveryDecision.copyWith(...)` or like so:`instanceOfRecoveryDecision.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RecoveryDecisionCWProxy get copyWith => _$RecoveryDecisionCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RecoveryDecision _$RecoveryDecisionFromJson(Map<String, dynamic> json) =>
    $checkedCreate('RecoveryDecision', json, ($checkedConvert) {
      final val = RecoveryDecision(
        note: $checkedConvert('note', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$RecoveryDecisionToJson(RecoveryDecision instance) =>
    <String, dynamic>{'note': ?instance.note};
