// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'legal_ref.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$LegalRefCWProxy {
  LegalRef citation(String citation);

  LegalRef act(String act);

  LegalRef section(String section);

  LegalRef subsection(String? subsection);

  LegalRef title(String? title);

  LegalRef inCorpus(bool inCorpus);

  LegalRef sourceKey(String? sourceKey);

  LegalRef versionNote(String? versionNote);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `LegalRef(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// LegalRef(...).copyWith(id: 12, name: "My name")
  /// ````
  LegalRef call({
    String citation,
    String act,
    String section,
    String? subsection,
    String? title,
    bool inCorpus,
    String? sourceKey,
    String? versionNote,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfLegalRef.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfLegalRef.copyWith.fieldName(...)`
class _$LegalRefCWProxyImpl implements _$LegalRefCWProxy {
  const _$LegalRefCWProxyImpl(this._value);

  final LegalRef _value;

  @override
  LegalRef citation(String citation) => this(citation: citation);

  @override
  LegalRef act(String act) => this(act: act);

  @override
  LegalRef section(String section) => this(section: section);

  @override
  LegalRef subsection(String? subsection) => this(subsection: subsection);

  @override
  LegalRef title(String? title) => this(title: title);

  @override
  LegalRef inCorpus(bool inCorpus) => this(inCorpus: inCorpus);

  @override
  LegalRef sourceKey(String? sourceKey) => this(sourceKey: sourceKey);

  @override
  LegalRef versionNote(String? versionNote) => this(versionNote: versionNote);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `LegalRef(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// LegalRef(...).copyWith(id: 12, name: "My name")
  /// ````
  LegalRef call({
    Object? citation = const $CopyWithPlaceholder(),
    Object? act = const $CopyWithPlaceholder(),
    Object? section = const $CopyWithPlaceholder(),
    Object? subsection = const $CopyWithPlaceholder(),
    Object? title = const $CopyWithPlaceholder(),
    Object? inCorpus = const $CopyWithPlaceholder(),
    Object? sourceKey = const $CopyWithPlaceholder(),
    Object? versionNote = const $CopyWithPlaceholder(),
  }) {
    return LegalRef(
      citation: citation == const $CopyWithPlaceholder()
          ? _value.citation
          // ignore: cast_nullable_to_non_nullable
          : citation as String,
      act: act == const $CopyWithPlaceholder()
          ? _value.act
          // ignore: cast_nullable_to_non_nullable
          : act as String,
      section: section == const $CopyWithPlaceholder()
          ? _value.section
          // ignore: cast_nullable_to_non_nullable
          : section as String,
      subsection: subsection == const $CopyWithPlaceholder()
          ? _value.subsection
          // ignore: cast_nullable_to_non_nullable
          : subsection as String?,
      title: title == const $CopyWithPlaceholder()
          ? _value.title
          // ignore: cast_nullable_to_non_nullable
          : title as String?,
      inCorpus: inCorpus == const $CopyWithPlaceholder()
          ? _value.inCorpus
          // ignore: cast_nullable_to_non_nullable
          : inCorpus as bool,
      sourceKey: sourceKey == const $CopyWithPlaceholder()
          ? _value.sourceKey
          // ignore: cast_nullable_to_non_nullable
          : sourceKey as String?,
      versionNote: versionNote == const $CopyWithPlaceholder()
          ? _value.versionNote
          // ignore: cast_nullable_to_non_nullable
          : versionNote as String?,
    );
  }
}

extension $LegalRefCopyWith on LegalRef {
  /// Returns a callable class that can be used as follows: `instanceOfLegalRef.copyWith(...)` or like so:`instanceOfLegalRef.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$LegalRefCWProxy get copyWith => _$LegalRefCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LegalRef _$LegalRefFromJson(Map<String, dynamic> json) =>
    $checkedCreate('LegalRef', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'citation',
          'act',
          'section',
          'subsection',
          'title',
          'inCorpus',
          'sourceKey',
          'versionNote',
        ],
      );
      final val = LegalRef(
        citation: $checkedConvert('citation', (v) => v as String),
        act: $checkedConvert('act', (v) => v as String),
        section: $checkedConvert('section', (v) => v as String),
        subsection: $checkedConvert('subsection', (v) => v as String?),
        title: $checkedConvert('title', (v) => v as String?),
        inCorpus: $checkedConvert('inCorpus', (v) => v as bool),
        sourceKey: $checkedConvert('sourceKey', (v) => v as String?),
        versionNote: $checkedConvert('versionNote', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$LegalRefToJson(LegalRef instance) => <String, dynamic>{
  'citation': instance.citation,
  'act': instance.act,
  'section': instance.section,
  'subsection': instance.subsection,
  'title': instance.title,
  'inCorpus': instance.inCorpus,
  'sourceKey': instance.sourceKey,
  'versionNote': instance.versionNote,
};
