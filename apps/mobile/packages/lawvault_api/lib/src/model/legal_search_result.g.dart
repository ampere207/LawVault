// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'legal_search_result.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$LegalSearchResultCWProxy {
  LegalSearchResult items(List<LegalHit> items);

  LegalSearchResult corpusEmpty(bool corpusEmpty);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `LegalSearchResult(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// LegalSearchResult(...).copyWith(id: 12, name: "My name")
  /// ````
  LegalSearchResult call({List<LegalHit> items, bool corpusEmpty});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfLegalSearchResult.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfLegalSearchResult.copyWith.fieldName(...)`
class _$LegalSearchResultCWProxyImpl implements _$LegalSearchResultCWProxy {
  const _$LegalSearchResultCWProxyImpl(this._value);

  final LegalSearchResult _value;

  @override
  LegalSearchResult items(List<LegalHit> items) => this(items: items);

  @override
  LegalSearchResult corpusEmpty(bool corpusEmpty) =>
      this(corpusEmpty: corpusEmpty);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `LegalSearchResult(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// LegalSearchResult(...).copyWith(id: 12, name: "My name")
  /// ````
  LegalSearchResult call({
    Object? items = const $CopyWithPlaceholder(),
    Object? corpusEmpty = const $CopyWithPlaceholder(),
  }) {
    return LegalSearchResult(
      items: items == const $CopyWithPlaceholder()
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<LegalHit>,
      corpusEmpty: corpusEmpty == const $CopyWithPlaceholder()
          ? _value.corpusEmpty
          // ignore: cast_nullable_to_non_nullable
          : corpusEmpty as bool,
    );
  }
}

extension $LegalSearchResultCopyWith on LegalSearchResult {
  /// Returns a callable class that can be used as follows: `instanceOfLegalSearchResult.copyWith(...)` or like so:`instanceOfLegalSearchResult.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$LegalSearchResultCWProxy get copyWith =>
      _$LegalSearchResultCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LegalSearchResult _$LegalSearchResultFromJson(Map<String, dynamic> json) =>
    $checkedCreate('LegalSearchResult', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['items', 'corpusEmpty']);
      final val = LegalSearchResult(
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map((e) => LegalHit.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        corpusEmpty: $checkedConvert('corpusEmpty', (v) => v as bool),
      );
      return val;
    });

Map<String, dynamic> _$LegalSearchResultToJson(LegalSearchResult instance) =>
    <String, dynamic>{
      'items': instance.items.map((e) => e.toJson()).toList(),
      'corpusEmpty': instance.corpusEmpty,
    };
