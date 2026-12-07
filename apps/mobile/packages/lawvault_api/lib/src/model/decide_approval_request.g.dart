// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'decide_approval_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$DecideApprovalRequestCWProxy {
  DecideApprovalRequest decision(DecideApprovalRequestDecisionEnum decision);

  DecideApprovalRequest note(String? note);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `DecideApprovalRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// DecideApprovalRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  DecideApprovalRequest call({
    DecideApprovalRequestDecisionEnum decision,
    String? note,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfDecideApprovalRequest.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfDecideApprovalRequest.copyWith.fieldName(...)`
class _$DecideApprovalRequestCWProxyImpl
    implements _$DecideApprovalRequestCWProxy {
  const _$DecideApprovalRequestCWProxyImpl(this._value);

  final DecideApprovalRequest _value;

  @override
  DecideApprovalRequest decision(DecideApprovalRequestDecisionEnum decision) =>
      this(decision: decision);

  @override
  DecideApprovalRequest note(String? note) => this(note: note);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `DecideApprovalRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// DecideApprovalRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  DecideApprovalRequest call({
    Object? decision = const $CopyWithPlaceholder(),
    Object? note = const $CopyWithPlaceholder(),
  }) {
    return DecideApprovalRequest(
      decision: decision == const $CopyWithPlaceholder()
          ? _value.decision
          // ignore: cast_nullable_to_non_nullable
          : decision as DecideApprovalRequestDecisionEnum,
      note: note == const $CopyWithPlaceholder()
          ? _value.note
          // ignore: cast_nullable_to_non_nullable
          : note as String?,
    );
  }
}

extension $DecideApprovalRequestCopyWith on DecideApprovalRequest {
  /// Returns a callable class that can be used as follows: `instanceOfDecideApprovalRequest.copyWith(...)` or like so:`instanceOfDecideApprovalRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$DecideApprovalRequestCWProxy get copyWith =>
      _$DecideApprovalRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DecideApprovalRequest _$DecideApprovalRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('DecideApprovalRequest', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['decision']);
  final val = DecideApprovalRequest(
    decision: $checkedConvert(
      'decision',
      (v) => $enumDecode(_$DecideApprovalRequestDecisionEnumEnumMap, v),
    ),
    note: $checkedConvert('note', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$DecideApprovalRequestToJson(
  DecideApprovalRequest instance,
) => <String, dynamic>{
  'decision': _$DecideApprovalRequestDecisionEnumEnumMap[instance.decision]!,
  'note': ?instance.note,
};

const _$DecideApprovalRequestDecisionEnumEnumMap = {
  DecideApprovalRequestDecisionEnum.APPROVE: 'APPROVE',
  DecideApprovalRequestDecisionEnum.REJECT: 'REJECT',
};
