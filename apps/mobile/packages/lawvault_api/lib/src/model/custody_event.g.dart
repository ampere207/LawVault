// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'custody_event.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CustodyEventCWProxy {
  CustodyEvent seq(int seq);

  CustodyEvent type(String type);

  CustodyEvent actorOrg(OrgCode actorOrg);

  CustodyEvent actor(PersonRef? actor);

  CustodyEvent actorRole(String actorRole);

  CustodyEvent fromOrg(OrgCode? fromOrg);

  CustodyEvent toOrg(OrgCode? toOrg);

  CustodyEvent toUser(PersonRef? toUser);

  CustodyEvent reason(String? reason);

  CustodyEvent refSeq(int? refSeq);

  CustodyEvent ledgerTxId(String ledgerTxId);

  CustodyEvent blockNumber(String? blockNumber);

  CustodyEvent occurredAt(DateTime occurredAt);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CustodyEvent(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CustodyEvent(...).copyWith(id: 12, name: "My name")
  /// ````
  CustodyEvent call({
    int seq,
    String type,
    OrgCode actorOrg,
    PersonRef? actor,
    String actorRole,
    OrgCode? fromOrg,
    OrgCode? toOrg,
    PersonRef? toUser,
    String? reason,
    int? refSeq,
    String ledgerTxId,
    String? blockNumber,
    DateTime occurredAt,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCustodyEvent.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCustodyEvent.copyWith.fieldName(...)`
class _$CustodyEventCWProxyImpl implements _$CustodyEventCWProxy {
  const _$CustodyEventCWProxyImpl(this._value);

  final CustodyEvent _value;

  @override
  CustodyEvent seq(int seq) => this(seq: seq);

  @override
  CustodyEvent type(String type) => this(type: type);

  @override
  CustodyEvent actorOrg(OrgCode actorOrg) => this(actorOrg: actorOrg);

  @override
  CustodyEvent actor(PersonRef? actor) => this(actor: actor);

  @override
  CustodyEvent actorRole(String actorRole) => this(actorRole: actorRole);

  @override
  CustodyEvent fromOrg(OrgCode? fromOrg) => this(fromOrg: fromOrg);

  @override
  CustodyEvent toOrg(OrgCode? toOrg) => this(toOrg: toOrg);

  @override
  CustodyEvent toUser(PersonRef? toUser) => this(toUser: toUser);

  @override
  CustodyEvent reason(String? reason) => this(reason: reason);

  @override
  CustodyEvent refSeq(int? refSeq) => this(refSeq: refSeq);

  @override
  CustodyEvent ledgerTxId(String ledgerTxId) => this(ledgerTxId: ledgerTxId);

  @override
  CustodyEvent blockNumber(String? blockNumber) =>
      this(blockNumber: blockNumber);

  @override
  CustodyEvent occurredAt(DateTime occurredAt) => this(occurredAt: occurredAt);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CustodyEvent(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CustodyEvent(...).copyWith(id: 12, name: "My name")
  /// ````
  CustodyEvent call({
    Object? seq = const $CopyWithPlaceholder(),
    Object? type = const $CopyWithPlaceholder(),
    Object? actorOrg = const $CopyWithPlaceholder(),
    Object? actor = const $CopyWithPlaceholder(),
    Object? actorRole = const $CopyWithPlaceholder(),
    Object? fromOrg = const $CopyWithPlaceholder(),
    Object? toOrg = const $CopyWithPlaceholder(),
    Object? toUser = const $CopyWithPlaceholder(),
    Object? reason = const $CopyWithPlaceholder(),
    Object? refSeq = const $CopyWithPlaceholder(),
    Object? ledgerTxId = const $CopyWithPlaceholder(),
    Object? blockNumber = const $CopyWithPlaceholder(),
    Object? occurredAt = const $CopyWithPlaceholder(),
  }) {
    return CustodyEvent(
      seq: seq == const $CopyWithPlaceholder()
          ? _value.seq
          // ignore: cast_nullable_to_non_nullable
          : seq as int,
      type: type == const $CopyWithPlaceholder()
          ? _value.type
          // ignore: cast_nullable_to_non_nullable
          : type as String,
      actorOrg: actorOrg == const $CopyWithPlaceholder()
          ? _value.actorOrg
          // ignore: cast_nullable_to_non_nullable
          : actorOrg as OrgCode,
      actor: actor == const $CopyWithPlaceholder()
          ? _value.actor
          // ignore: cast_nullable_to_non_nullable
          : actor as PersonRef?,
      actorRole: actorRole == const $CopyWithPlaceholder()
          ? _value.actorRole
          // ignore: cast_nullable_to_non_nullable
          : actorRole as String,
      fromOrg: fromOrg == const $CopyWithPlaceholder()
          ? _value.fromOrg
          // ignore: cast_nullable_to_non_nullable
          : fromOrg as OrgCode?,
      toOrg: toOrg == const $CopyWithPlaceholder()
          ? _value.toOrg
          // ignore: cast_nullable_to_non_nullable
          : toOrg as OrgCode?,
      toUser: toUser == const $CopyWithPlaceholder()
          ? _value.toUser
          // ignore: cast_nullable_to_non_nullable
          : toUser as PersonRef?,
      reason: reason == const $CopyWithPlaceholder()
          ? _value.reason
          // ignore: cast_nullable_to_non_nullable
          : reason as String?,
      refSeq: refSeq == const $CopyWithPlaceholder()
          ? _value.refSeq
          // ignore: cast_nullable_to_non_nullable
          : refSeq as int?,
      ledgerTxId: ledgerTxId == const $CopyWithPlaceholder()
          ? _value.ledgerTxId
          // ignore: cast_nullable_to_non_nullable
          : ledgerTxId as String,
      blockNumber: blockNumber == const $CopyWithPlaceholder()
          ? _value.blockNumber
          // ignore: cast_nullable_to_non_nullable
          : blockNumber as String?,
      occurredAt: occurredAt == const $CopyWithPlaceholder()
          ? _value.occurredAt
          // ignore: cast_nullable_to_non_nullable
          : occurredAt as DateTime,
    );
  }
}

extension $CustodyEventCopyWith on CustodyEvent {
  /// Returns a callable class that can be used as follows: `instanceOfCustodyEvent.copyWith(...)` or like so:`instanceOfCustodyEvent.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CustodyEventCWProxy get copyWith => _$CustodyEventCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustodyEvent _$CustodyEventFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CustodyEvent', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'seq',
          'type',
          'actorOrg',
          'actor',
          'actorRole',
          'fromOrg',
          'toOrg',
          'toUser',
          'reason',
          'refSeq',
          'ledgerTxId',
          'blockNumber',
          'occurredAt',
        ],
      );
      final val = CustodyEvent(
        seq: $checkedConvert('seq', (v) => (v as num).toInt()),
        type: $checkedConvert('type', (v) => v as String),
        actorOrg: $checkedConvert(
          'actorOrg',
          (v) => $enumDecode(_$OrgCodeEnumMap, v),
        ),
        actor: $checkedConvert(
          'actor',
          (v) =>
              v == null ? null : PersonRef.fromJson(v as Map<String, dynamic>),
        ),
        actorRole: $checkedConvert('actorRole', (v) => v as String),
        fromOrg: $checkedConvert(
          'fromOrg',
          (v) => $enumDecodeNullable(_$OrgCodeEnumMap, v),
        ),
        toOrg: $checkedConvert(
          'toOrg',
          (v) => $enumDecodeNullable(_$OrgCodeEnumMap, v),
        ),
        toUser: $checkedConvert(
          'toUser',
          (v) =>
              v == null ? null : PersonRef.fromJson(v as Map<String, dynamic>),
        ),
        reason: $checkedConvert('reason', (v) => v as String?),
        refSeq: $checkedConvert('refSeq', (v) => (v as num?)?.toInt()),
        ledgerTxId: $checkedConvert('ledgerTxId', (v) => v as String),
        blockNumber: $checkedConvert('blockNumber', (v) => v as String?),
        occurredAt: $checkedConvert(
          'occurredAt',
          (v) => DateTime.parse(v as String),
        ),
      );
      return val;
    });

Map<String, dynamic> _$CustodyEventToJson(CustodyEvent instance) =>
    <String, dynamic>{
      'seq': instance.seq,
      'type': instance.type,
      'actorOrg': _$OrgCodeEnumMap[instance.actorOrg]!,
      'actor': instance.actor?.toJson(),
      'actorRole': instance.actorRole,
      'fromOrg': _$OrgCodeEnumMap[instance.fromOrg],
      'toOrg': _$OrgCodeEnumMap[instance.toOrg],
      'toUser': instance.toUser?.toJson(),
      'reason': instance.reason,
      'refSeq': instance.refSeq,
      'ledgerTxId': instance.ledgerTxId,
      'blockNumber': instance.blockNumber,
      'occurredAt': instance.occurredAt.toIso8601String(),
    };

const _$OrgCodeEnumMap = {
  OrgCode.POLICE: 'POLICE',
  OrgCode.FSL: 'FSL',
  OrgCode.COURT: 'COURT',
};
