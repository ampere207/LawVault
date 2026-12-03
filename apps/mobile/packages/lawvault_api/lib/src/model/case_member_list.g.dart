// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'case_member_list.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CaseMemberListCWProxy {
  CaseMemberList items(List<CaseMember> items);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CaseMemberList(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CaseMemberList(...).copyWith(id: 12, name: "My name")
  /// ````
  CaseMemberList call({List<CaseMember> items});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCaseMemberList.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCaseMemberList.copyWith.fieldName(...)`
class _$CaseMemberListCWProxyImpl implements _$CaseMemberListCWProxy {
  const _$CaseMemberListCWProxyImpl(this._value);

  final CaseMemberList _value;

  @override
  CaseMemberList items(List<CaseMember> items) => this(items: items);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CaseMemberList(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CaseMemberList(...).copyWith(id: 12, name: "My name")
  /// ````
  CaseMemberList call({Object? items = const $CopyWithPlaceholder()}) {
    return CaseMemberList(
      items: items == const $CopyWithPlaceholder()
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<CaseMember>,
    );
  }
}

extension $CaseMemberListCopyWith on CaseMemberList {
  /// Returns a callable class that can be used as follows: `instanceOfCaseMemberList.copyWith(...)` or like so:`instanceOfCaseMemberList.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CaseMemberListCWProxy get copyWith => _$CaseMemberListCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CaseMemberList _$CaseMemberListFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CaseMemberList', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['items']);
      final val = CaseMemberList(
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map((e) => CaseMember.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$CaseMemberListToJson(CaseMemberList instance) =>
    <String, dynamic>{'items': instance.items.map((e) => e.toJson()).toList()};
