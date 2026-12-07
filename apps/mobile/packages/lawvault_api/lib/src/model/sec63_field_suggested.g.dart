// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sec63_field_suggested.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$Sec63FieldSuggestedCWProxy {
  Sec63FieldSuggested text(String? text);

  Sec63FieldSuggested ticks(List<String>? ticks);

  Sec63FieldSuggested source_(String source_);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Sec63FieldSuggested(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Sec63FieldSuggested(...).copyWith(id: 12, name: "My name")
  /// ````
  Sec63FieldSuggested call({String? text, List<String>? ticks, String source_});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfSec63FieldSuggested.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfSec63FieldSuggested.copyWith.fieldName(...)`
class _$Sec63FieldSuggestedCWProxyImpl implements _$Sec63FieldSuggestedCWProxy {
  const _$Sec63FieldSuggestedCWProxyImpl(this._value);

  final Sec63FieldSuggested _value;

  @override
  Sec63FieldSuggested text(String? text) => this(text: text);

  @override
  Sec63FieldSuggested ticks(List<String>? ticks) => this(ticks: ticks);

  @override
  Sec63FieldSuggested source_(String source_) => this(source_: source_);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Sec63FieldSuggested(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Sec63FieldSuggested(...).copyWith(id: 12, name: "My name")
  /// ````
  Sec63FieldSuggested call({
    Object? text = const $CopyWithPlaceholder(),
    Object? ticks = const $CopyWithPlaceholder(),
    Object? source_ = const $CopyWithPlaceholder(),
  }) {
    return Sec63FieldSuggested(
      text: text == const $CopyWithPlaceholder()
          ? _value.text
          // ignore: cast_nullable_to_non_nullable
          : text as String?,
      ticks: ticks == const $CopyWithPlaceholder()
          ? _value.ticks
          // ignore: cast_nullable_to_non_nullable
          : ticks as List<String>?,
      source_: source_ == const $CopyWithPlaceholder()
          ? _value.source_
          // ignore: cast_nullable_to_non_nullable
          : source_ as String,
    );
  }
}

extension $Sec63FieldSuggestedCopyWith on Sec63FieldSuggested {
  /// Returns a callable class that can be used as follows: `instanceOfSec63FieldSuggested.copyWith(...)` or like so:`instanceOfSec63FieldSuggested.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$Sec63FieldSuggestedCWProxy get copyWith =>
      _$Sec63FieldSuggestedCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Sec63FieldSuggested _$Sec63FieldSuggestedFromJson(Map<String, dynamic> json) =>
    $checkedCreate('Sec63FieldSuggested', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['text', 'ticks', 'source']);
      final val = Sec63FieldSuggested(
        text: $checkedConvert('text', (v) => v as String?),
        ticks: $checkedConvert(
          'ticks',
          (v) => (v as List<dynamic>?)?.map((e) => e as String).toList(),
        ),
        source_: $checkedConvert('source', (v) => v as String),
      );
      return val;
    }, fieldKeyMap: const {'source_': 'source'});

Map<String, dynamic> _$Sec63FieldSuggestedToJson(
  Sec63FieldSuggested instance,
) => <String, dynamic>{
  'text': instance.text,
  'ticks': instance.ticks,
  'source': instance.source_,
};
