// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'custody_timeline.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CustodyTimelineCWProxy {
  CustodyTimeline evidenceId(String evidenceId);

  CustodyTimeline status(EvidenceStatus status);

  CustodyTimeline onLedger(bool onLedger);

  CustodyTimeline holderOrg(OrgCode? holderOrg);

  CustodyTimeline holder(PersonRef? holder);

  CustodyTimeline pending(CustodyTimelinePending? pending);

  CustodyTimeline events(List<CustodyEvent> events);

  CustodyTimeline queued(List<QueuedLedgerOp> queued);

  CustodyTimeline legalHold(bool legalHold);

  CustodyTimeline can(CustodyTimelineCan can);

  CustodyTimeline approvals(CustodyTimelineApprovals approvals);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CustodyTimeline(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CustodyTimeline(...).copyWith(id: 12, name: "My name")
  /// ````
  CustodyTimeline call({
    String evidenceId,
    EvidenceStatus status,
    bool onLedger,
    OrgCode? holderOrg,
    PersonRef? holder,
    CustodyTimelinePending? pending,
    List<CustodyEvent> events,
    List<QueuedLedgerOp> queued,
    bool legalHold,
    CustodyTimelineCan can,
    CustodyTimelineApprovals approvals,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCustodyTimeline.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCustodyTimeline.copyWith.fieldName(...)`
class _$CustodyTimelineCWProxyImpl implements _$CustodyTimelineCWProxy {
  const _$CustodyTimelineCWProxyImpl(this._value);

  final CustodyTimeline _value;

  @override
  CustodyTimeline evidenceId(String evidenceId) => this(evidenceId: evidenceId);

  @override
  CustodyTimeline status(EvidenceStatus status) => this(status: status);

  @override
  CustodyTimeline onLedger(bool onLedger) => this(onLedger: onLedger);

  @override
  CustodyTimeline holderOrg(OrgCode? holderOrg) => this(holderOrg: holderOrg);

  @override
  CustodyTimeline holder(PersonRef? holder) => this(holder: holder);

  @override
  CustodyTimeline pending(CustodyTimelinePending? pending) =>
      this(pending: pending);

  @override
  CustodyTimeline events(List<CustodyEvent> events) => this(events: events);

  @override
  CustodyTimeline queued(List<QueuedLedgerOp> queued) => this(queued: queued);

  @override
  CustodyTimeline legalHold(bool legalHold) => this(legalHold: legalHold);

  @override
  CustodyTimeline can(CustodyTimelineCan can) => this(can: can);

  @override
  CustodyTimeline approvals(CustodyTimelineApprovals approvals) =>
      this(approvals: approvals);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CustodyTimeline(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CustodyTimeline(...).copyWith(id: 12, name: "My name")
  /// ````
  CustodyTimeline call({
    Object? evidenceId = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? onLedger = const $CopyWithPlaceholder(),
    Object? holderOrg = const $CopyWithPlaceholder(),
    Object? holder = const $CopyWithPlaceholder(),
    Object? pending = const $CopyWithPlaceholder(),
    Object? events = const $CopyWithPlaceholder(),
    Object? queued = const $CopyWithPlaceholder(),
    Object? legalHold = const $CopyWithPlaceholder(),
    Object? can = const $CopyWithPlaceholder(),
    Object? approvals = const $CopyWithPlaceholder(),
  }) {
    return CustodyTimeline(
      evidenceId: evidenceId == const $CopyWithPlaceholder()
          ? _value.evidenceId
          // ignore: cast_nullable_to_non_nullable
          : evidenceId as String,
      status: status == const $CopyWithPlaceholder()
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as EvidenceStatus,
      onLedger: onLedger == const $CopyWithPlaceholder()
          ? _value.onLedger
          // ignore: cast_nullable_to_non_nullable
          : onLedger as bool,
      holderOrg: holderOrg == const $CopyWithPlaceholder()
          ? _value.holderOrg
          // ignore: cast_nullable_to_non_nullable
          : holderOrg as OrgCode?,
      holder: holder == const $CopyWithPlaceholder()
          ? _value.holder
          // ignore: cast_nullable_to_non_nullable
          : holder as PersonRef?,
      pending: pending == const $CopyWithPlaceholder()
          ? _value.pending
          // ignore: cast_nullable_to_non_nullable
          : pending as CustodyTimelinePending?,
      events: events == const $CopyWithPlaceholder()
          ? _value.events
          // ignore: cast_nullable_to_non_nullable
          : events as List<CustodyEvent>,
      queued: queued == const $CopyWithPlaceholder()
          ? _value.queued
          // ignore: cast_nullable_to_non_nullable
          : queued as List<QueuedLedgerOp>,
      legalHold: legalHold == const $CopyWithPlaceholder()
          ? _value.legalHold
          // ignore: cast_nullable_to_non_nullable
          : legalHold as bool,
      can: can == const $CopyWithPlaceholder()
          ? _value.can
          // ignore: cast_nullable_to_non_nullable
          : can as CustodyTimelineCan,
      approvals: approvals == const $CopyWithPlaceholder()
          ? _value.approvals
          // ignore: cast_nullable_to_non_nullable
          : approvals as CustodyTimelineApprovals,
    );
  }
}

extension $CustodyTimelineCopyWith on CustodyTimeline {
  /// Returns a callable class that can be used as follows: `instanceOfCustodyTimeline.copyWith(...)` or like so:`instanceOfCustodyTimeline.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CustodyTimelineCWProxy get copyWith => _$CustodyTimelineCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustodyTimeline _$CustodyTimelineFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CustodyTimeline', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'evidenceId',
          'status',
          'onLedger',
          'holderOrg',
          'holder',
          'pending',
          'events',
          'queued',
          'legalHold',
          'can',
          'approvals',
        ],
      );
      final val = CustodyTimeline(
        evidenceId: $checkedConvert('evidenceId', (v) => v as String),
        status: $checkedConvert(
          'status',
          (v) => $enumDecode(_$EvidenceStatusEnumMap, v),
        ),
        onLedger: $checkedConvert('onLedger', (v) => v as bool),
        holderOrg: $checkedConvert(
          'holderOrg',
          (v) => $enumDecodeNullable(_$OrgCodeEnumMap, v),
        ),
        holder: $checkedConvert(
          'holder',
          (v) =>
              v == null ? null : PersonRef.fromJson(v as Map<String, dynamic>),
        ),
        pending: $checkedConvert(
          'pending',
          (v) => v == null
              ? null
              : CustodyTimelinePending.fromJson(v as Map<String, dynamic>),
        ),
        events: $checkedConvert(
          'events',
          (v) => (v as List<dynamic>)
              .map((e) => CustodyEvent.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        queued: $checkedConvert(
          'queued',
          (v) => (v as List<dynamic>)
              .map((e) => QueuedLedgerOp.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        legalHold: $checkedConvert('legalHold', (v) => v as bool),
        can: $checkedConvert(
          'can',
          (v) => CustodyTimelineCan.fromJson(v as Map<String, dynamic>),
        ),
        approvals: $checkedConvert(
          'approvals',
          (v) => CustodyTimelineApprovals.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$CustodyTimelineToJson(CustodyTimeline instance) =>
    <String, dynamic>{
      'evidenceId': instance.evidenceId,
      'status': _$EvidenceStatusEnumMap[instance.status]!,
      'onLedger': instance.onLedger,
      'holderOrg': _$OrgCodeEnumMap[instance.holderOrg],
      'holder': instance.holder?.toJson(),
      'pending': instance.pending?.toJson(),
      'events': instance.events.map((e) => e.toJson()).toList(),
      'queued': instance.queued.map((e) => e.toJson()).toList(),
      'legalHold': instance.legalHold,
      'can': instance.can.toJson(),
      'approvals': instance.approvals.toJson(),
    };

const _$EvidenceStatusEnumMap = {
  EvidenceStatus.RECEIVED: 'RECEIVED',
  EvidenceStatus.VERIFYING: 'VERIFYING',
  EvidenceStatus.REGISTERED: 'REGISTERED',
  EvidenceStatus.REJECTED: 'REJECTED',
  EvidenceStatus.IN_CUSTODY: 'IN_CUSTODY',
  EvidenceStatus.TRANSFER_PENDING: 'TRANSFER_PENDING',
  EvidenceStatus.UNDER_EXAMINATION: 'UNDER_EXAMINATION',
  EvidenceStatus.SUBMITTED_TO_COURT: 'SUBMITTED_TO_COURT',
  EvidenceStatus.DISPOSAL_PENDING: 'DISPOSAL_PENDING',
  EvidenceStatus.DISPOSED: 'DISPOSED',
};

const _$OrgCodeEnumMap = {
  OrgCode.POLICE: 'POLICE',
  OrgCode.FSL: 'FSL',
  OrgCode.COURT: 'COURT',
};
