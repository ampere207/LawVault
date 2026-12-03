// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'case_member_candidate_list.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CaseMemberCandidateListCWProxy {
  CaseMemberCandidateList items(List<CaseMemberCandidateListItemsInner> items);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CaseMemberCandidateList(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CaseMemberCandidateList(...).copyWith(id: 12, name: "My name")
  /// ````
  CaseMemberCandidateList call({List<CaseMemberCandidateListItemsInner> items});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCaseMemberCandidateList.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCaseMemberCandidateList.copyWith.fieldName(...)`
class _$CaseMemberCandidateListCWProxyImpl
    implements _$CaseMemberCandidateListCWProxy {
  const _$CaseMemberCandidateListCWProxyImpl(this._value);

  final CaseMemberCandidateList _value;

  @override
  CaseMemberCandidateList items(
    List<CaseMemberCandidateListItemsInner> items,
  ) => this(items: items);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CaseMemberCandidateList(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CaseMemberCandidateList(...).copyWith(id: 12, name: "My name")
  /// ````
  CaseMemberCandidateList call({Object? items = const $CopyWithPlaceholder()}) {
    return CaseMemberCandidateList(
      items: items == const $CopyWithPlaceholder()
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<CaseMemberCandidateListItemsInner>,
    );
  }
}

extension $CaseMemberCandidateListCopyWith on CaseMemberCandidateList {
  /// Returns a callable class that can be used as follows: `instanceOfCaseMemberCandidateList.copyWith(...)` or like so:`instanceOfCaseMemberCandidateList.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CaseMemberCandidateListCWProxy get copyWith =>
      _$CaseMemberCandidateListCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CaseMemberCandidateList _$CaseMemberCandidateListFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CaseMemberCandidateList', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['items']);
  final val = CaseMemberCandidateList(
    items: $checkedConvert(
      'items',
      (v) => (v as List<dynamic>)
          .map(
            (e) => CaseMemberCandidateListItemsInner.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$CaseMemberCandidateListToJson(
  CaseMemberCandidateList instance,
) => <String, dynamic>{'items': instance.items.map((e) => e.toJson()).toList()};
