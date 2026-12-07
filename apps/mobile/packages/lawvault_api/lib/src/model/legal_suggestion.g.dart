// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'legal_suggestion.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$LegalSuggestionCWProxy {
  LegalSuggestion items(List<LegalHit> items);

  LegalSuggestion lowConfidence(bool lowConfidence);

  LegalSuggestion notice(String notice);

  LegalSuggestion corpusEmpty(bool corpusEmpty);

  LegalSuggestion droppedUncited(int droppedUncited);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `LegalSuggestion(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// LegalSuggestion(...).copyWith(id: 12, name: "My name")
  /// ````
  LegalSuggestion call({
    List<LegalHit> items,
    bool lowConfidence,
    String notice,
    bool corpusEmpty,
    int droppedUncited,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfLegalSuggestion.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfLegalSuggestion.copyWith.fieldName(...)`
class _$LegalSuggestionCWProxyImpl implements _$LegalSuggestionCWProxy {
  const _$LegalSuggestionCWProxyImpl(this._value);

  final LegalSuggestion _value;

  @override
  LegalSuggestion items(List<LegalHit> items) => this(items: items);

  @override
  LegalSuggestion lowConfidence(bool lowConfidence) =>
      this(lowConfidence: lowConfidence);

  @override
  LegalSuggestion notice(String notice) => this(notice: notice);

  @override
  LegalSuggestion corpusEmpty(bool corpusEmpty) =>
      this(corpusEmpty: corpusEmpty);

  @override
  LegalSuggestion droppedUncited(int droppedUncited) =>
      this(droppedUncited: droppedUncited);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `LegalSuggestion(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// LegalSuggestion(...).copyWith(id: 12, name: "My name")
  /// ````
  LegalSuggestion call({
    Object? items = const $CopyWithPlaceholder(),
    Object? lowConfidence = const $CopyWithPlaceholder(),
    Object? notice = const $CopyWithPlaceholder(),
    Object? corpusEmpty = const $CopyWithPlaceholder(),
    Object? droppedUncited = const $CopyWithPlaceholder(),
  }) {
    return LegalSuggestion(
      items: items == const $CopyWithPlaceholder()
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<LegalHit>,
      lowConfidence: lowConfidence == const $CopyWithPlaceholder()
          ? _value.lowConfidence
          // ignore: cast_nullable_to_non_nullable
          : lowConfidence as bool,
      notice: notice == const $CopyWithPlaceholder()
          ? _value.notice
          // ignore: cast_nullable_to_non_nullable
          : notice as String,
      corpusEmpty: corpusEmpty == const $CopyWithPlaceholder()
          ? _value.corpusEmpty
          // ignore: cast_nullable_to_non_nullable
          : corpusEmpty as bool,
      droppedUncited: droppedUncited == const $CopyWithPlaceholder()
          ? _value.droppedUncited
          // ignore: cast_nullable_to_non_nullable
          : droppedUncited as int,
    );
  }
}

extension $LegalSuggestionCopyWith on LegalSuggestion {
  /// Returns a callable class that can be used as follows: `instanceOfLegalSuggestion.copyWith(...)` or like so:`instanceOfLegalSuggestion.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$LegalSuggestionCWProxy get copyWith => _$LegalSuggestionCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LegalSuggestion _$LegalSuggestionFromJson(Map<String, dynamic> json) =>
    $checkedCreate('LegalSuggestion', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'items',
          'lowConfidence',
          'notice',
          'corpusEmpty',
          'droppedUncited',
        ],
      );
      final val = LegalSuggestion(
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map((e) => LegalHit.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        lowConfidence: $checkedConvert('lowConfidence', (v) => v as bool),
        notice: $checkedConvert('notice', (v) => v as String),
        corpusEmpty: $checkedConvert('corpusEmpty', (v) => v as bool),
        droppedUncited: $checkedConvert(
          'droppedUncited',
          (v) => (v as num).toInt(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$LegalSuggestionToJson(LegalSuggestion instance) =>
    <String, dynamic>{
      'items': instance.items.map((e) => e.toJson()).toList(),
      'lowConfidence': instance.lowConfidence,
      'notice': instance.notice,
      'corpusEmpty': instance.corpusEmpty,
      'droppedUncited': instance.droppedUncited,
    };
