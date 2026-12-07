// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'legal_section_maps_from_inner.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$LegalSectionMapsFromInnerCWProxy {
  LegalSectionMapsFromInner act(String act);

  LegalSectionMapsFromInner section(String section);

  LegalSectionMapsFromInner note(String? note);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `LegalSectionMapsFromInner(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// LegalSectionMapsFromInner(...).copyWith(id: 12, name: "My name")
  /// ````
  LegalSectionMapsFromInner call({String act, String section, String? note});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfLegalSectionMapsFromInner.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfLegalSectionMapsFromInner.copyWith.fieldName(...)`
class _$LegalSectionMapsFromInnerCWProxyImpl
    implements _$LegalSectionMapsFromInnerCWProxy {
  const _$LegalSectionMapsFromInnerCWProxyImpl(this._value);

  final LegalSectionMapsFromInner _value;

  @override
  LegalSectionMapsFromInner act(String act) => this(act: act);

  @override
  LegalSectionMapsFromInner section(String section) => this(section: section);

  @override
  LegalSectionMapsFromInner note(String? note) => this(note: note);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `LegalSectionMapsFromInner(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// LegalSectionMapsFromInner(...).copyWith(id: 12, name: "My name")
  /// ````
  LegalSectionMapsFromInner call({
    Object? act = const $CopyWithPlaceholder(),
    Object? section = const $CopyWithPlaceholder(),
    Object? note = const $CopyWithPlaceholder(),
  }) {
    return LegalSectionMapsFromInner(
      act: act == const $CopyWithPlaceholder()
          ? _value.act
          // ignore: cast_nullable_to_non_nullable
          : act as String,
      section: section == const $CopyWithPlaceholder()
          ? _value.section
          // ignore: cast_nullable_to_non_nullable
          : section as String,
      note: note == const $CopyWithPlaceholder()
          ? _value.note
          // ignore: cast_nullable_to_non_nullable
          : note as String?,
    );
  }
}

extension $LegalSectionMapsFromInnerCopyWith on LegalSectionMapsFromInner {
  /// Returns a callable class that can be used as follows: `instanceOfLegalSectionMapsFromInner.copyWith(...)` or like so:`instanceOfLegalSectionMapsFromInner.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$LegalSectionMapsFromInnerCWProxy get copyWith =>
      _$LegalSectionMapsFromInnerCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LegalSectionMapsFromInner _$LegalSectionMapsFromInnerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('LegalSectionMapsFromInner', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['act', 'section', 'note']);
  final val = LegalSectionMapsFromInner(
    act: $checkedConvert('act', (v) => v as String),
    section: $checkedConvert('section', (v) => v as String),
    note: $checkedConvert('note', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$LegalSectionMapsFromInnerToJson(
  LegalSectionMapsFromInner instance,
) => <String, dynamic>{
  'act': instance.act,
  'section': instance.section,
  'note': instance.note,
};
