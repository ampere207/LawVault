// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'legal_section.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$LegalSectionCWProxy {
  LegalSection act(String act);

  LegalSection section(String section);

  LegalSection citation(String citation);

  LegalSection title(String title);

  LegalSection chapter(String? chapter);

  LegalSection parts(List<LegalSectionPartsInner> parts);

  LegalSection source_(LegalHitSource source_);

  LegalSection mapsFrom(List<LegalSectionMapsFromInner> mapsFrom);

  LegalSection mapsTo(List<LegalSectionMapsFromInner> mapsTo);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `LegalSection(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// LegalSection(...).copyWith(id: 12, name: "My name")
  /// ````
  LegalSection call({
    String act,
    String section,
    String citation,
    String title,
    String? chapter,
    List<LegalSectionPartsInner> parts,
    LegalHitSource source_,
    List<LegalSectionMapsFromInner> mapsFrom,
    List<LegalSectionMapsFromInner> mapsTo,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfLegalSection.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfLegalSection.copyWith.fieldName(...)`
class _$LegalSectionCWProxyImpl implements _$LegalSectionCWProxy {
  const _$LegalSectionCWProxyImpl(this._value);

  final LegalSection _value;

  @override
  LegalSection act(String act) => this(act: act);

  @override
  LegalSection section(String section) => this(section: section);

  @override
  LegalSection citation(String citation) => this(citation: citation);

  @override
  LegalSection title(String title) => this(title: title);

  @override
  LegalSection chapter(String? chapter) => this(chapter: chapter);

  @override
  LegalSection parts(List<LegalSectionPartsInner> parts) => this(parts: parts);

  @override
  LegalSection source_(LegalHitSource source_) => this(source_: source_);

  @override
  LegalSection mapsFrom(List<LegalSectionMapsFromInner> mapsFrom) =>
      this(mapsFrom: mapsFrom);

  @override
  LegalSection mapsTo(List<LegalSectionMapsFromInner> mapsTo) =>
      this(mapsTo: mapsTo);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `LegalSection(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// LegalSection(...).copyWith(id: 12, name: "My name")
  /// ````
  LegalSection call({
    Object? act = const $CopyWithPlaceholder(),
    Object? section = const $CopyWithPlaceholder(),
    Object? citation = const $CopyWithPlaceholder(),
    Object? title = const $CopyWithPlaceholder(),
    Object? chapter = const $CopyWithPlaceholder(),
    Object? parts = const $CopyWithPlaceholder(),
    Object? source_ = const $CopyWithPlaceholder(),
    Object? mapsFrom = const $CopyWithPlaceholder(),
    Object? mapsTo = const $CopyWithPlaceholder(),
  }) {
    return LegalSection(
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
      title: title == const $CopyWithPlaceholder()
          ? _value.title
          // ignore: cast_nullable_to_non_nullable
          : title as String,
      chapter: chapter == const $CopyWithPlaceholder()
          ? _value.chapter
          // ignore: cast_nullable_to_non_nullable
          : chapter as String?,
      parts: parts == const $CopyWithPlaceholder()
          ? _value.parts
          // ignore: cast_nullable_to_non_nullable
          : parts as List<LegalSectionPartsInner>,
      source_: source_ == const $CopyWithPlaceholder()
          ? _value.source_
          // ignore: cast_nullable_to_non_nullable
          : source_ as LegalHitSource,
      mapsFrom: mapsFrom == const $CopyWithPlaceholder()
          ? _value.mapsFrom
          // ignore: cast_nullable_to_non_nullable
          : mapsFrom as List<LegalSectionMapsFromInner>,
      mapsTo: mapsTo == const $CopyWithPlaceholder()
          ? _value.mapsTo
          // ignore: cast_nullable_to_non_nullable
          : mapsTo as List<LegalSectionMapsFromInner>,
    );
  }
}

extension $LegalSectionCopyWith on LegalSection {
  /// Returns a callable class that can be used as follows: `instanceOfLegalSection.copyWith(...)` or like so:`instanceOfLegalSection.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$LegalSectionCWProxy get copyWith => _$LegalSectionCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LegalSection _$LegalSectionFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('LegalSection', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'act',
      'section',
      'citation',
      'title',
      'chapter',
      'parts',
      'source',
      'mapsFrom',
      'mapsTo',
    ],
  );
  final val = LegalSection(
    act: $checkedConvert('act', (v) => v as String),
    section: $checkedConvert('section', (v) => v as String),
    citation: $checkedConvert('citation', (v) => v as String),
    title: $checkedConvert('title', (v) => v as String),
    chapter: $checkedConvert('chapter', (v) => v as String?),
    parts: $checkedConvert(
      'parts',
      (v) => (v as List<dynamic>)
          .map(
            (e) => LegalSectionPartsInner.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    ),
    source_: $checkedConvert(
      'source',
      (v) => LegalHitSource.fromJson(v as Map<String, dynamic>),
    ),
    mapsFrom: $checkedConvert(
      'mapsFrom',
      (v) => (v as List<dynamic>)
          .map(
            (e) =>
                LegalSectionMapsFromInner.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    ),
    mapsTo: $checkedConvert(
      'mapsTo',
      (v) => (v as List<dynamic>)
          .map(
            (e) =>
                LegalSectionMapsFromInner.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    ),
  );
  return val;
}, fieldKeyMap: const {'source_': 'source'});

Map<String, dynamic> _$LegalSectionToJson(LegalSection instance) =>
    <String, dynamic>{
      'act': instance.act,
      'section': instance.section,
      'citation': instance.citation,
      'title': instance.title,
      'chapter': instance.chapter,
      'parts': instance.parts.map((e) => e.toJson()).toList(),
      'source': instance.source_.toJson(),
      'mapsFrom': instance.mapsFrom.map((e) => e.toJson()).toList(),
      'mapsTo': instance.mapsTo.map((e) => e.toJson()).toList(),
    };
