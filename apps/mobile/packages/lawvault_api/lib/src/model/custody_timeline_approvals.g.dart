// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'custody_timeline_approvals.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CustodyTimelineApprovalsCWProxy {
  CustodyTimelineApprovals crossOrgTransfer(ApprovalNeed crossOrgTransfer);

  CustodyTimelineApprovals transfers(
    List<CustodyTimelineApprovalsTransfersInner> transfers,
  );

  CustodyTimelineApprovals setLegalHold(ApprovalNeed setLegalHold);

  CustodyTimelineApprovals releaseLegalHold(ApprovalNeed releaseLegalHold);

  CustodyTimelineApprovals dispose(ApprovalNeed dispose);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CustodyTimelineApprovals(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CustodyTimelineApprovals(...).copyWith(id: 12, name: "My name")
  /// ````
  CustodyTimelineApprovals call({
    ApprovalNeed crossOrgTransfer,
    List<CustodyTimelineApprovalsTransfersInner> transfers,
    ApprovalNeed setLegalHold,
    ApprovalNeed releaseLegalHold,
    ApprovalNeed dispose,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCustodyTimelineApprovals.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCustodyTimelineApprovals.copyWith.fieldName(...)`
class _$CustodyTimelineApprovalsCWProxyImpl
    implements _$CustodyTimelineApprovalsCWProxy {
  const _$CustodyTimelineApprovalsCWProxyImpl(this._value);

  final CustodyTimelineApprovals _value;

  @override
  CustodyTimelineApprovals crossOrgTransfer(ApprovalNeed crossOrgTransfer) =>
      this(crossOrgTransfer: crossOrgTransfer);

  @override
  CustodyTimelineApprovals transfers(
    List<CustodyTimelineApprovalsTransfersInner> transfers,
  ) => this(transfers: transfers);

  @override
  CustodyTimelineApprovals setLegalHold(ApprovalNeed setLegalHold) =>
      this(setLegalHold: setLegalHold);

  @override
  CustodyTimelineApprovals releaseLegalHold(ApprovalNeed releaseLegalHold) =>
      this(releaseLegalHold: releaseLegalHold);

  @override
  CustodyTimelineApprovals dispose(ApprovalNeed dispose) =>
      this(dispose: dispose);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CustodyTimelineApprovals(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CustodyTimelineApprovals(...).copyWith(id: 12, name: "My name")
  /// ````
  CustodyTimelineApprovals call({
    Object? crossOrgTransfer = const $CopyWithPlaceholder(),
    Object? transfers = const $CopyWithPlaceholder(),
    Object? setLegalHold = const $CopyWithPlaceholder(),
    Object? releaseLegalHold = const $CopyWithPlaceholder(),
    Object? dispose = const $CopyWithPlaceholder(),
  }) {
    return CustodyTimelineApprovals(
      crossOrgTransfer: crossOrgTransfer == const $CopyWithPlaceholder()
          ? _value.crossOrgTransfer
          // ignore: cast_nullable_to_non_nullable
          : crossOrgTransfer as ApprovalNeed,
      transfers: transfers == const $CopyWithPlaceholder()
          ? _value.transfers
          // ignore: cast_nullable_to_non_nullable
          : transfers as List<CustodyTimelineApprovalsTransfersInner>,
      setLegalHold: setLegalHold == const $CopyWithPlaceholder()
          ? _value.setLegalHold
          // ignore: cast_nullable_to_non_nullable
          : setLegalHold as ApprovalNeed,
      releaseLegalHold: releaseLegalHold == const $CopyWithPlaceholder()
          ? _value.releaseLegalHold
          // ignore: cast_nullable_to_non_nullable
          : releaseLegalHold as ApprovalNeed,
      dispose: dispose == const $CopyWithPlaceholder()
          ? _value.dispose
          // ignore: cast_nullable_to_non_nullable
          : dispose as ApprovalNeed,
    );
  }
}

extension $CustodyTimelineApprovalsCopyWith on CustodyTimelineApprovals {
  /// Returns a callable class that can be used as follows: `instanceOfCustodyTimelineApprovals.copyWith(...)` or like so:`instanceOfCustodyTimelineApprovals.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CustodyTimelineApprovalsCWProxy get copyWith =>
      _$CustodyTimelineApprovalsCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustodyTimelineApprovals _$CustodyTimelineApprovalsFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CustodyTimelineApprovals', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'crossOrgTransfer',
      'transfers',
      'setLegalHold',
      'releaseLegalHold',
      'dispose',
    ],
  );
  final val = CustodyTimelineApprovals(
    crossOrgTransfer: $checkedConvert(
      'crossOrgTransfer',
      (v) => $enumDecode(_$ApprovalNeedEnumMap, v),
    ),
    transfers: $checkedConvert(
      'transfers',
      (v) => (v as List<dynamic>)
          .map(
            (e) => CustodyTimelineApprovalsTransfersInner.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList(),
    ),
    setLegalHold: $checkedConvert(
      'setLegalHold',
      (v) => $enumDecode(_$ApprovalNeedEnumMap, v),
    ),
    releaseLegalHold: $checkedConvert(
      'releaseLegalHold',
      (v) => $enumDecode(_$ApprovalNeedEnumMap, v),
    ),
    dispose: $checkedConvert(
      'dispose',
      (v) => $enumDecode(_$ApprovalNeedEnumMap, v),
    ),
  );
  return val;
});

Map<String, dynamic> _$CustodyTimelineApprovalsToJson(
  CustodyTimelineApprovals instance,
) => <String, dynamic>{
  'crossOrgTransfer': _$ApprovalNeedEnumMap[instance.crossOrgTransfer]!,
  'transfers': instance.transfers.map((e) => e.toJson()).toList(),
  'setLegalHold': _$ApprovalNeedEnumMap[instance.setLegalHold]!,
  'releaseLegalHold': _$ApprovalNeedEnumMap[instance.releaseLegalHold]!,
  'dispose': _$ApprovalNeedEnumMap[instance.dispose]!,
};

const _$ApprovalNeedEnumMap = {
  ApprovalNeed.NONE: 'NONE',
  ApprovalNeed.REQUIRED: 'REQUIRED',
  ApprovalNeed.REQUESTED: 'REQUESTED',
  ApprovalNeed.APPROVED: 'APPROVED',
};
