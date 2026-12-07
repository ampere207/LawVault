// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'custody_timeline_approvals_transfers_inner.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CustodyTimelineApprovalsTransfersInnerCWProxy {
  CustodyTimelineApprovalsTransfersInner toOrg(OrgCode toOrg);

  CustodyTimelineApprovalsTransfersInner state(
    CustodyTimelineApprovalsTransfersInnerStateEnum state,
  );

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CustodyTimelineApprovalsTransfersInner(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CustodyTimelineApprovalsTransfersInner(...).copyWith(id: 12, name: "My name")
  /// ````
  CustodyTimelineApprovalsTransfersInner call({
    OrgCode toOrg,
    CustodyTimelineApprovalsTransfersInnerStateEnum state,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCustodyTimelineApprovalsTransfersInner.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCustodyTimelineApprovalsTransfersInner.copyWith.fieldName(...)`
class _$CustodyTimelineApprovalsTransfersInnerCWProxyImpl
    implements _$CustodyTimelineApprovalsTransfersInnerCWProxy {
  const _$CustodyTimelineApprovalsTransfersInnerCWProxyImpl(this._value);

  final CustodyTimelineApprovalsTransfersInner _value;

  @override
  CustodyTimelineApprovalsTransfersInner toOrg(OrgCode toOrg) =>
      this(toOrg: toOrg);

  @override
  CustodyTimelineApprovalsTransfersInner state(
    CustodyTimelineApprovalsTransfersInnerStateEnum state,
  ) => this(state: state);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CustodyTimelineApprovalsTransfersInner(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CustodyTimelineApprovalsTransfersInner(...).copyWith(id: 12, name: "My name")
  /// ````
  CustodyTimelineApprovalsTransfersInner call({
    Object? toOrg = const $CopyWithPlaceholder(),
    Object? state = const $CopyWithPlaceholder(),
  }) {
    return CustodyTimelineApprovalsTransfersInner(
      toOrg: toOrg == const $CopyWithPlaceholder()
          ? _value.toOrg
          // ignore: cast_nullable_to_non_nullable
          : toOrg as OrgCode,
      state: state == const $CopyWithPlaceholder()
          ? _value.state
          // ignore: cast_nullable_to_non_nullable
          : state as CustodyTimelineApprovalsTransfersInnerStateEnum,
    );
  }
}

extension $CustodyTimelineApprovalsTransfersInnerCopyWith
    on CustodyTimelineApprovalsTransfersInner {
  /// Returns a callable class that can be used as follows: `instanceOfCustodyTimelineApprovalsTransfersInner.copyWith(...)` or like so:`instanceOfCustodyTimelineApprovalsTransfersInner.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CustodyTimelineApprovalsTransfersInnerCWProxy get copyWith =>
      _$CustodyTimelineApprovalsTransfersInnerCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustodyTimelineApprovalsTransfersInner
_$CustodyTimelineApprovalsTransfersInnerFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CustodyTimelineApprovalsTransfersInner', json, (
      $checkedConvert,
    ) {
      $checkKeys(json, requiredKeys: const ['toOrg', 'state']);
      final val = CustodyTimelineApprovalsTransfersInner(
        toOrg: $checkedConvert(
          'toOrg',
          (v) => $enumDecode(_$OrgCodeEnumMap, v),
        ),
        state: $checkedConvert(
          'state',
          (v) => $enumDecode(
            _$CustodyTimelineApprovalsTransfersInnerStateEnumEnumMap,
            v,
          ),
        ),
      );
      return val;
    });

Map<String, dynamic> _$CustodyTimelineApprovalsTransfersInnerToJson(
  CustodyTimelineApprovalsTransfersInner instance,
) => <String, dynamic>{
  'toOrg': _$OrgCodeEnumMap[instance.toOrg]!,
  'state':
      _$CustodyTimelineApprovalsTransfersInnerStateEnumEnumMap[instance.state]!,
};

const _$OrgCodeEnumMap = {
  OrgCode.POLICE: 'POLICE',
  OrgCode.FSL: 'FSL',
  OrgCode.COURT: 'COURT',
};

const _$CustodyTimelineApprovalsTransfersInnerStateEnumEnumMap = {
  CustodyTimelineApprovalsTransfersInnerStateEnum.REQUESTED: 'REQUESTED',
  CustodyTimelineApprovalsTransfersInnerStateEnum.APPROVED: 'APPROVED',
};
