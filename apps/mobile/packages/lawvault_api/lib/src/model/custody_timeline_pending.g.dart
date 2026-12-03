// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'custody_timeline_pending.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CustodyTimelinePendingCWProxy {
  CustodyTimelinePending seq(int seq);

  CustodyTimelinePending kind(CustodyTimelinePendingKindEnum kind);

  CustodyTimelinePending toOrg(OrgCode toOrg);

  CustodyTimelinePending toUser(PersonRef? toUser);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CustodyTimelinePending(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CustodyTimelinePending(...).copyWith(id: 12, name: "My name")
  /// ````
  CustodyTimelinePending call({
    int seq,
    CustodyTimelinePendingKindEnum kind,
    OrgCode toOrg,
    PersonRef? toUser,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCustodyTimelinePending.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCustodyTimelinePending.copyWith.fieldName(...)`
class _$CustodyTimelinePendingCWProxyImpl
    implements _$CustodyTimelinePendingCWProxy {
  const _$CustodyTimelinePendingCWProxyImpl(this._value);

  final CustodyTimelinePending _value;

  @override
  CustodyTimelinePending seq(int seq) => this(seq: seq);

  @override
  CustodyTimelinePending kind(CustodyTimelinePendingKindEnum kind) =>
      this(kind: kind);

  @override
  CustodyTimelinePending toOrg(OrgCode toOrg) => this(toOrg: toOrg);

  @override
  CustodyTimelinePending toUser(PersonRef? toUser) => this(toUser: toUser);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CustodyTimelinePending(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CustodyTimelinePending(...).copyWith(id: 12, name: "My name")
  /// ````
  CustodyTimelinePending call({
    Object? seq = const $CopyWithPlaceholder(),
    Object? kind = const $CopyWithPlaceholder(),
    Object? toOrg = const $CopyWithPlaceholder(),
    Object? toUser = const $CopyWithPlaceholder(),
  }) {
    return CustodyTimelinePending(
      seq: seq == const $CopyWithPlaceholder()
          ? _value.seq
          // ignore: cast_nullable_to_non_nullable
          : seq as int,
      kind: kind == const $CopyWithPlaceholder()
          ? _value.kind
          // ignore: cast_nullable_to_non_nullable
          : kind as CustodyTimelinePendingKindEnum,
      toOrg: toOrg == const $CopyWithPlaceholder()
          ? _value.toOrg
          // ignore: cast_nullable_to_non_nullable
          : toOrg as OrgCode,
      toUser: toUser == const $CopyWithPlaceholder()
          ? _value.toUser
          // ignore: cast_nullable_to_non_nullable
          : toUser as PersonRef?,
    );
  }
}

extension $CustodyTimelinePendingCopyWith on CustodyTimelinePending {
  /// Returns a callable class that can be used as follows: `instanceOfCustodyTimelinePending.copyWith(...)` or like so:`instanceOfCustodyTimelinePending.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CustodyTimelinePendingCWProxy get copyWith =>
      _$CustodyTimelinePendingCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustodyTimelinePending _$CustodyTimelinePendingFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CustodyTimelinePending', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['seq', 'kind', 'toOrg', 'toUser']);
  final val = CustodyTimelinePending(
    seq: $checkedConvert('seq', (v) => (v as num).toInt()),
    kind: $checkedConvert(
      'kind',
      (v) => $enumDecode(_$CustodyTimelinePendingKindEnumEnumMap, v),
    ),
    toOrg: $checkedConvert('toOrg', (v) => $enumDecode(_$OrgCodeEnumMap, v)),
    toUser: $checkedConvert(
      'toUser',
      (v) => v == null ? null : PersonRef.fromJson(v as Map<String, dynamic>),
    ),
  );
  return val;
});

Map<String, dynamic> _$CustodyTimelinePendingToJson(
  CustodyTimelinePending instance,
) => <String, dynamic>{
  'seq': instance.seq,
  'kind': _$CustodyTimelinePendingKindEnumEnumMap[instance.kind]!,
  'toOrg': _$OrgCodeEnumMap[instance.toOrg]!,
  'toUser': instance.toUser?.toJson(),
};

const _$CustodyTimelinePendingKindEnumEnumMap = {
  CustodyTimelinePendingKindEnum.TRANSFER: 'TRANSFER',
  CustodyTimelinePendingKindEnum.COURT: 'COURT',
};

const _$OrgCodeEnumMap = {
  OrgCode.POLICE: 'POLICE',
  OrgCode.FSL: 'FSL',
  OrgCode.COURT: 'COURT',
};
