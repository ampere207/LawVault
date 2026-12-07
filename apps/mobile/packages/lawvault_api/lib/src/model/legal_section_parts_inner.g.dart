// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'legal_section_parts_inner.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$LegalSectionPartsInnerCWProxy {
  LegalSectionPartsInner subsection(String? subsection);

  LegalSectionPartsInner text(String text);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `LegalSectionPartsInner(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// LegalSectionPartsInner(...).copyWith(id: 12, name: "My name")
  /// ````
  LegalSectionPartsInner call({String? subsection, String text});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfLegalSectionPartsInner.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfLegalSectionPartsInner.copyWith.fieldName(...)`
class _$LegalSectionPartsInnerCWProxyImpl
    implements _$LegalSectionPartsInnerCWProxy {
  const _$LegalSectionPartsInnerCWProxyImpl(this._value);

  final LegalSectionPartsInner _value;

  @override
  LegalSectionPartsInner subsection(String? subsection) =>
      this(subsection: subsection);

  @override
  LegalSectionPartsInner text(String text) => this(text: text);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `LegalSectionPartsInner(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// LegalSectionPartsInner(...).copyWith(id: 12, name: "My name")
  /// ````
  LegalSectionPartsInner call({
    Object? subsection = const $CopyWithPlaceholder(),
    Object? text = const $CopyWithPlaceholder(),
  }) {
    return LegalSectionPartsInner(
      subsection: subsection == const $CopyWithPlaceholder()
          ? _value.subsection
          // ignore: cast_nullable_to_non_nullable
          : subsection as String?,
      text: text == const $CopyWithPlaceholder()
          ? _value.text
          // ignore: cast_nullable_to_non_nullable
          : text as String,
    );
  }
}

extension $LegalSectionPartsInnerCopyWith on LegalSectionPartsInner {
  /// Returns a callable class that can be used as follows: `instanceOfLegalSectionPartsInner.copyWith(...)` or like so:`instanceOfLegalSectionPartsInner.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$LegalSectionPartsInnerCWProxy get copyWith =>
      _$LegalSectionPartsInnerCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LegalSectionPartsInner _$LegalSectionPartsInnerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('LegalSectionPartsInner', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['subsection', 'text']);
  final val = LegalSectionPartsInner(
    subsection: $checkedConvert('subsection', (v) => v as String?),
    text: $checkedConvert('text', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$LegalSectionPartsInnerToJson(
  LegalSectionPartsInner instance,
) => <String, dynamic>{
  'subsection': instance.subsection,
  'text': instance.text,
};
