// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'legal_suggest_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$LegalSuggestRequestCWProxy {
  LegalSuggestRequest text(String? text);

  LegalSuggestRequest acts(List<String>? acts);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `LegalSuggestRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// LegalSuggestRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  LegalSuggestRequest call({String? text, List<String>? acts});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfLegalSuggestRequest.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfLegalSuggestRequest.copyWith.fieldName(...)`
class _$LegalSuggestRequestCWProxyImpl implements _$LegalSuggestRequestCWProxy {
  const _$LegalSuggestRequestCWProxyImpl(this._value);

  final LegalSuggestRequest _value;

  @override
  LegalSuggestRequest text(String? text) => this(text: text);

  @override
  LegalSuggestRequest acts(List<String>? acts) => this(acts: acts);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `LegalSuggestRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// LegalSuggestRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  LegalSuggestRequest call({
    Object? text = const $CopyWithPlaceholder(),
    Object? acts = const $CopyWithPlaceholder(),
  }) {
    return LegalSuggestRequest(
      text: text == const $CopyWithPlaceholder()
          ? _value.text
          // ignore: cast_nullable_to_non_nullable
          : text as String?,
      acts: acts == const $CopyWithPlaceholder()
          ? _value.acts
          // ignore: cast_nullable_to_non_nullable
          : acts as List<String>?,
    );
  }
}

extension $LegalSuggestRequestCopyWith on LegalSuggestRequest {
  /// Returns a callable class that can be used as follows: `instanceOfLegalSuggestRequest.copyWith(...)` or like so:`instanceOfLegalSuggestRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$LegalSuggestRequestCWProxy get copyWith =>
      _$LegalSuggestRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LegalSuggestRequest _$LegalSuggestRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('LegalSuggestRequest', json, ($checkedConvert) {
      final val = LegalSuggestRequest(
        text: $checkedConvert('text', (v) => v as String?),
        acts: $checkedConvert(
          'acts',
          (v) => (v as List<dynamic>?)?.map((e) => e as String).toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$LegalSuggestRequestToJson(
  LegalSuggestRequest instance,
) => <String, dynamic>{'text': ?instance.text, 'acts': ?instance.acts};
