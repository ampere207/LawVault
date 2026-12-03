// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'custody_inbox_item_pending.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CustodyInboxItemPendingCWProxy {
  CustodyInboxItemPending seq(int seq);

  CustodyInboxItemPending kind(CustodyInboxItemPendingKindEnum kind);

  CustodyInboxItemPending fromOrg(OrgCode? fromOrg);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CustodyInboxItemPending(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CustodyInboxItemPending(...).copyWith(id: 12, name: "My name")
  /// ````
  CustodyInboxItemPending call({
    int seq,
    CustodyInboxItemPendingKindEnum kind,
    OrgCode? fromOrg,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCustodyInboxItemPending.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCustodyInboxItemPending.copyWith.fieldName(...)`
class _$CustodyInboxItemPendingCWProxyImpl
    implements _$CustodyInboxItemPendingCWProxy {
  const _$CustodyInboxItemPendingCWProxyImpl(this._value);

  final CustodyInboxItemPending _value;

  @override
  CustodyInboxItemPending seq(int seq) => this(seq: seq);

  @override
  CustodyInboxItemPending kind(CustodyInboxItemPendingKindEnum kind) =>
      this(kind: kind);

  @override
  CustodyInboxItemPending fromOrg(OrgCode? fromOrg) => this(fromOrg: fromOrg);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CustodyInboxItemPending(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CustodyInboxItemPending(...).copyWith(id: 12, name: "My name")
  /// ````
  CustodyInboxItemPending call({
    Object? seq = const $CopyWithPlaceholder(),
    Object? kind = const $CopyWithPlaceholder(),
    Object? fromOrg = const $CopyWithPlaceholder(),
  }) {
    return CustodyInboxItemPending(
      seq: seq == const $CopyWithPlaceholder()
          ? _value.seq
          // ignore: cast_nullable_to_non_nullable
          : seq as int,
      kind: kind == const $CopyWithPlaceholder()
          ? _value.kind
          // ignore: cast_nullable_to_non_nullable
          : kind as CustodyInboxItemPendingKindEnum,
      fromOrg: fromOrg == const $CopyWithPlaceholder()
          ? _value.fromOrg
          // ignore: cast_nullable_to_non_nullable
          : fromOrg as OrgCode?,
    );
  }
}

extension $CustodyInboxItemPendingCopyWith on CustodyInboxItemPending {
  /// Returns a callable class that can be used as follows: `instanceOfCustodyInboxItemPending.copyWith(...)` or like so:`instanceOfCustodyInboxItemPending.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CustodyInboxItemPendingCWProxy get copyWith =>
      _$CustodyInboxItemPendingCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustodyInboxItemPending _$CustodyInboxItemPendingFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CustodyInboxItemPending', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['seq', 'kind', 'fromOrg']);
  final val = CustodyInboxItemPending(
    seq: $checkedConvert('seq', (v) => (v as num).toInt()),
    kind: $checkedConvert(
      'kind',
      (v) => $enumDecode(_$CustodyInboxItemPendingKindEnumEnumMap, v),
    ),
    fromOrg: $checkedConvert(
      'fromOrg',
      (v) => $enumDecodeNullable(_$OrgCodeEnumMap, v),
    ),
  );
  return val;
});

Map<String, dynamic> _$CustodyInboxItemPendingToJson(
  CustodyInboxItemPending instance,
) => <String, dynamic>{
  'seq': instance.seq,
  'kind': _$CustodyInboxItemPendingKindEnumEnumMap[instance.kind]!,
  'fromOrg': _$OrgCodeEnumMap[instance.fromOrg],
};

const _$CustodyInboxItemPendingKindEnumEnumMap = {
  CustodyInboxItemPendingKindEnum.TRANSFER: 'TRANSFER',
  CustodyInboxItemPendingKindEnum.COURT: 'COURT',
};

const _$OrgCodeEnumMap = {
  OrgCode.POLICE: 'POLICE',
  OrgCode.FSL: 'FSL',
  OrgCode.COURT: 'COURT',
};
