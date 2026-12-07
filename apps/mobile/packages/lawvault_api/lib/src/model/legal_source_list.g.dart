// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'legal_source_list.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$LegalSourceListCWProxy {
  LegalSourceList items(List<LegalSource> items);

  LegalSourceList mappingCount(int mappingCount);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `LegalSourceList(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// LegalSourceList(...).copyWith(id: 12, name: "My name")
  /// ````
  LegalSourceList call({List<LegalSource> items, int mappingCount});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfLegalSourceList.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfLegalSourceList.copyWith.fieldName(...)`
class _$LegalSourceListCWProxyImpl implements _$LegalSourceListCWProxy {
  const _$LegalSourceListCWProxyImpl(this._value);

  final LegalSourceList _value;

  @override
  LegalSourceList items(List<LegalSource> items) => this(items: items);

  @override
  LegalSourceList mappingCount(int mappingCount) =>
      this(mappingCount: mappingCount);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `LegalSourceList(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// LegalSourceList(...).copyWith(id: 12, name: "My name")
  /// ````
  LegalSourceList call({
    Object? items = const $CopyWithPlaceholder(),
    Object? mappingCount = const $CopyWithPlaceholder(),
  }) {
    return LegalSourceList(
      items: items == const $CopyWithPlaceholder()
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<LegalSource>,
      mappingCount: mappingCount == const $CopyWithPlaceholder()
          ? _value.mappingCount
          // ignore: cast_nullable_to_non_nullable
          : mappingCount as int,
    );
  }
}

extension $LegalSourceListCopyWith on LegalSourceList {
  /// Returns a callable class that can be used as follows: `instanceOfLegalSourceList.copyWith(...)` or like so:`instanceOfLegalSourceList.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$LegalSourceListCWProxy get copyWith => _$LegalSourceListCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LegalSourceList _$LegalSourceListFromJson(Map<String, dynamic> json) =>
    $checkedCreate('LegalSourceList', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['items', 'mappingCount']);
      final val = LegalSourceList(
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map((e) => LegalSource.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        mappingCount: $checkedConvert(
          'mappingCount',
          (v) => (v as num).toInt(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$LegalSourceListToJson(LegalSourceList instance) =>
    <String, dynamic>{
      'items': instance.items.map((e) => e.toJson()).toList(),
      'mappingCount': instance.mappingCount,
    };
