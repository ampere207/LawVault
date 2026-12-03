// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'custody_inbox_item.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CustodyInboxItemCWProxy {
  CustodyInboxItem evidence(EvidenceSummary evidence);

  CustodyInboxItem caseCode(String caseCode);

  CustodyInboxItem pending(CustodyInboxItemPending? pending);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CustodyInboxItem(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CustodyInboxItem(...).copyWith(id: 12, name: "My name")
  /// ````
  CustodyInboxItem call({
    EvidenceSummary evidence,
    String caseCode,
    CustodyInboxItemPending? pending,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCustodyInboxItem.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCustodyInboxItem.copyWith.fieldName(...)`
class _$CustodyInboxItemCWProxyImpl implements _$CustodyInboxItemCWProxy {
  const _$CustodyInboxItemCWProxyImpl(this._value);

  final CustodyInboxItem _value;

  @override
  CustodyInboxItem evidence(EvidenceSummary evidence) =>
      this(evidence: evidence);

  @override
  CustodyInboxItem caseCode(String caseCode) => this(caseCode: caseCode);

  @override
  CustodyInboxItem pending(CustodyInboxItemPending? pending) =>
      this(pending: pending);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CustodyInboxItem(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CustodyInboxItem(...).copyWith(id: 12, name: "My name")
  /// ````
  CustodyInboxItem call({
    Object? evidence = const $CopyWithPlaceholder(),
    Object? caseCode = const $CopyWithPlaceholder(),
    Object? pending = const $CopyWithPlaceholder(),
  }) {
    return CustodyInboxItem(
      evidence: evidence == const $CopyWithPlaceholder()
          ? _value.evidence
          // ignore: cast_nullable_to_non_nullable
          : evidence as EvidenceSummary,
      caseCode: caseCode == const $CopyWithPlaceholder()
          ? _value.caseCode
          // ignore: cast_nullable_to_non_nullable
          : caseCode as String,
      pending: pending == const $CopyWithPlaceholder()
          ? _value.pending
          // ignore: cast_nullable_to_non_nullable
          : pending as CustodyInboxItemPending?,
    );
  }
}

extension $CustodyInboxItemCopyWith on CustodyInboxItem {
  /// Returns a callable class that can be used as follows: `instanceOfCustodyInboxItem.copyWith(...)` or like so:`instanceOfCustodyInboxItem.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CustodyInboxItemCWProxy get copyWith => _$CustodyInboxItemCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustodyInboxItem _$CustodyInboxItemFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CustodyInboxItem', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['evidence', 'caseCode', 'pending']);
      final val = CustodyInboxItem(
        evidence: $checkedConvert(
          'evidence',
          (v) => EvidenceSummary.fromJson(v as Map<String, dynamic>),
        ),
        caseCode: $checkedConvert('caseCode', (v) => v as String),
        pending: $checkedConvert(
          'pending',
          (v) => v == null
              ? null
              : CustodyInboxItemPending.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$CustodyInboxItemToJson(CustodyInboxItem instance) =>
    <String, dynamic>{
      'evidence': instance.evidence.toJson(),
      'caseCode': instance.caseCode,
      'pending': instance.pending?.toJson(),
    };
