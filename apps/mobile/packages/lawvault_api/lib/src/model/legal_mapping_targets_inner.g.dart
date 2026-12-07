// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'legal_mapping_targets_inner.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$LegalMappingTargetsInnerCWProxy {
  LegalMappingTargetsInner act(String act);

  LegalMappingTargetsInner section(String section);

  LegalMappingTargetsInner citation(String citation);

  LegalMappingTargetsInner note(String? note);

  LegalMappingTargetsInner title(String? title);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `LegalMappingTargetsInner(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// LegalMappingTargetsInner(...).copyWith(id: 12, name: "My name")
  /// ````
  LegalMappingTargetsInner call({
    String act,
    String section,
    String citation,
    String? note,
    String? title,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfLegalMappingTargetsInner.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfLegalMappingTargetsInner.copyWith.fieldName(...)`
class _$LegalMappingTargetsInnerCWProxyImpl
    implements _$LegalMappingTargetsInnerCWProxy {
  const _$LegalMappingTargetsInnerCWProxyImpl(this._value);

  final LegalMappingTargetsInner _value;

  @override
  LegalMappingTargetsInner act(String act) => this(act: act);

  @override
  LegalMappingTargetsInner section(String section) => this(section: section);

  @override
  LegalMappingTargetsInner citation(String citation) =>
      this(citation: citation);

  @override
  LegalMappingTargetsInner note(String? note) => this(note: note);

  @override
  LegalMappingTargetsInner title(String? title) => this(title: title);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `LegalMappingTargetsInner(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// LegalMappingTargetsInner(...).copyWith(id: 12, name: "My name")
  /// ````
  LegalMappingTargetsInner call({
    Object? act = const $CopyWithPlaceholder(),
    Object? section = const $CopyWithPlaceholder(),
    Object? citation = const $CopyWithPlaceholder(),
    Object? note = const $CopyWithPlaceholder(),
    Object? title = const $CopyWithPlaceholder(),
  }) {
    return LegalMappingTargetsInner(
      act: act == const $CopyWithPlaceholder()
          ? _value.act
          // ignore: cast_nullable_to_non_nullable
          : act as String,
      section: section == const $CopyWithPlaceholder()
          ? _value.section
          // ignore: cast_nullable_to_non_nullable
          : section as String,
      citation: citation == const $CopyWithPlaceholder()
          ? _value.citation
          // ignore: cast_nullable_to_non_nullable
          : citation as String,
      note: note == const $CopyWithPlaceholder()
          ? _value.note
          // ignore: cast_nullable_to_non_nullable
          : note as String?,
      title: title == const $CopyWithPlaceholder()
          ? _value.title
          // ignore: cast_nullable_to_non_nullable
          : title as String?,
    );
  }
}

extension $LegalMappingTargetsInnerCopyWith on LegalMappingTargetsInner {
  /// Returns a callable class that can be used as follows: `instanceOfLegalMappingTargetsInner.copyWith(...)` or like so:`instanceOfLegalMappingTargetsInner.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$LegalMappingTargetsInnerCWProxy get copyWith =>
      _$LegalMappingTargetsInnerCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LegalMappingTargetsInner _$LegalMappingTargetsInnerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('LegalMappingTargetsInner', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['act', 'section', 'citation', 'note', 'title'],
  );
  final val = LegalMappingTargetsInner(
    act: $checkedConvert('act', (v) => v as String),
    section: $checkedConvert('section', (v) => v as String),
    citation: $checkedConvert('citation', (v) => v as String),
    note: $checkedConvert('note', (v) => v as String?),
    title: $checkedConvert('title', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$LegalMappingTargetsInnerToJson(
  LegalMappingTargetsInner instance,
) => <String, dynamic>{
  'act': instance.act,
  'section': instance.section,
  'citation': instance.citation,
  'note': instance.note,
  'title': instance.title,
};
