// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'case_list.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CaseListCWProxy {
  CaseList items(List<CaseSummary> items);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CaseList(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CaseList(...).copyWith(id: 12, name: "My name")
  /// ````
  CaseList call({List<CaseSummary> items});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCaseList.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCaseList.copyWith.fieldName(...)`
class _$CaseListCWProxyImpl implements _$CaseListCWProxy {
  const _$CaseListCWProxyImpl(this._value);

  final CaseList _value;

  @override
  CaseList items(List<CaseSummary> items) => this(items: items);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CaseList(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CaseList(...).copyWith(id: 12, name: "My name")
  /// ````
  CaseList call({Object? items = const $CopyWithPlaceholder()}) {
    return CaseList(
      items: items == const $CopyWithPlaceholder()
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<CaseSummary>,
    );
  }
}

extension $CaseListCopyWith on CaseList {
  /// Returns a callable class that can be used as follows: `instanceOfCaseList.copyWith(...)` or like so:`instanceOfCaseList.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CaseListCWProxy get copyWith => _$CaseListCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CaseList _$CaseListFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CaseList', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['items']);
      final val = CaseList(
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map((e) => CaseSummary.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$CaseListToJson(CaseList instance) => <String, dynamic>{
  'items': instance.items.map((e) => e.toJson()).toList(),
};
