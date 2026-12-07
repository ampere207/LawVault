// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'approval_decisions_inner.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ApprovalDecisionsInnerCWProxy {
  ApprovalDecisionsInner user(PersonRef? user);

  ApprovalDecisionsInner decision(ApprovalDecisionsInnerDecisionEnum decision);

  ApprovalDecisionsInner note(String? note);

  ApprovalDecisionsInner at(DateTime at);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ApprovalDecisionsInner(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ApprovalDecisionsInner(...).copyWith(id: 12, name: "My name")
  /// ````
  ApprovalDecisionsInner call({
    PersonRef? user,
    ApprovalDecisionsInnerDecisionEnum decision,
    String? note,
    DateTime at,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfApprovalDecisionsInner.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfApprovalDecisionsInner.copyWith.fieldName(...)`
class _$ApprovalDecisionsInnerCWProxyImpl
    implements _$ApprovalDecisionsInnerCWProxy {
  const _$ApprovalDecisionsInnerCWProxyImpl(this._value);

  final ApprovalDecisionsInner _value;

  @override
  ApprovalDecisionsInner user(PersonRef? user) => this(user: user);

  @override
  ApprovalDecisionsInner decision(
    ApprovalDecisionsInnerDecisionEnum decision,
  ) => this(decision: decision);

  @override
  ApprovalDecisionsInner note(String? note) => this(note: note);

  @override
  ApprovalDecisionsInner at(DateTime at) => this(at: at);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ApprovalDecisionsInner(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ApprovalDecisionsInner(...).copyWith(id: 12, name: "My name")
  /// ````
  ApprovalDecisionsInner call({
    Object? user = const $CopyWithPlaceholder(),
    Object? decision = const $CopyWithPlaceholder(),
    Object? note = const $CopyWithPlaceholder(),
    Object? at = const $CopyWithPlaceholder(),
  }) {
    return ApprovalDecisionsInner(
      user: user == const $CopyWithPlaceholder()
          ? _value.user
          // ignore: cast_nullable_to_non_nullable
          : user as PersonRef?,
      decision: decision == const $CopyWithPlaceholder()
          ? _value.decision
          // ignore: cast_nullable_to_non_nullable
          : decision as ApprovalDecisionsInnerDecisionEnum,
      note: note == const $CopyWithPlaceholder()
          ? _value.note
          // ignore: cast_nullable_to_non_nullable
          : note as String?,
      at: at == const $CopyWithPlaceholder()
          ? _value.at
          // ignore: cast_nullable_to_non_nullable
          : at as DateTime,
    );
  }
}

extension $ApprovalDecisionsInnerCopyWith on ApprovalDecisionsInner {
  /// Returns a callable class that can be used as follows: `instanceOfApprovalDecisionsInner.copyWith(...)` or like so:`instanceOfApprovalDecisionsInner.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ApprovalDecisionsInnerCWProxy get copyWith =>
      _$ApprovalDecisionsInnerCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ApprovalDecisionsInner _$ApprovalDecisionsInnerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ApprovalDecisionsInner', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['user', 'decision', 'note', 'at']);
  final val = ApprovalDecisionsInner(
    user: $checkedConvert(
      'user',
      (v) => v == null ? null : PersonRef.fromJson(v as Map<String, dynamic>),
    ),
    decision: $checkedConvert(
      'decision',
      (v) => $enumDecode(_$ApprovalDecisionsInnerDecisionEnumEnumMap, v),
    ),
    note: $checkedConvert('note', (v) => v as String?),
    at: $checkedConvert('at', (v) => DateTime.parse(v as String)),
  );
  return val;
});

Map<String, dynamic> _$ApprovalDecisionsInnerToJson(
  ApprovalDecisionsInner instance,
) => <String, dynamic>{
  'user': instance.user?.toJson(),
  'decision': _$ApprovalDecisionsInnerDecisionEnumEnumMap[instance.decision]!,
  'note': instance.note,
  'at': instance.at.toIso8601String(),
};

const _$ApprovalDecisionsInnerDecisionEnumEnumMap = {
  ApprovalDecisionsInnerDecisionEnum.APPROVE: 'APPROVE',
  ApprovalDecisionsInnerDecisionEnum.REJECT: 'REJECT',
};
