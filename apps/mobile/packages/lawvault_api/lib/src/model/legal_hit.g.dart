// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'legal_hit.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$LegalHitCWProxy {
  LegalHit act(String act);

  LegalHit section(String section);

  LegalHit subsection(String? subsection);

  LegalHit citation(String citation);

  LegalHit title(String title);

  LegalHit chapter(String? chapter);

  LegalHit excerpt(String excerpt);

  LegalHit matchedTerms(List<String> matchedTerms);

  LegalHit score(num score);

  LegalHit source_(LegalHitSource source_);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `LegalHit(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// LegalHit(...).copyWith(id: 12, name: "My name")
  /// ````
  LegalHit call({
    String act,
    String section,
    String? subsection,
    String citation,
    String title,
    String? chapter,
    String excerpt,
    List<String> matchedTerms,
    num score,
    LegalHitSource source_,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfLegalHit.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfLegalHit.copyWith.fieldName(...)`
class _$LegalHitCWProxyImpl implements _$LegalHitCWProxy {
  const _$LegalHitCWProxyImpl(this._value);

  final LegalHit _value;

  @override
  LegalHit act(String act) => this(act: act);

  @override
  LegalHit section(String section) => this(section: section);

  @override
  LegalHit subsection(String? subsection) => this(subsection: subsection);

  @override
  LegalHit citation(String citation) => this(citation: citation);

  @override
  LegalHit title(String title) => this(title: title);

  @override
  LegalHit chapter(String? chapter) => this(chapter: chapter);

  @override
  LegalHit excerpt(String excerpt) => this(excerpt: excerpt);

  @override
  LegalHit matchedTerms(List<String> matchedTerms) =>
      this(matchedTerms: matchedTerms);

  @override
  LegalHit score(num score) => this(score: score);

  @override
  LegalHit source_(LegalHitSource source_) => this(source_: source_);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `LegalHit(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// LegalHit(...).copyWith(id: 12, name: "My name")
  /// ````
  LegalHit call({
    Object? act = const $CopyWithPlaceholder(),
    Object? section = const $CopyWithPlaceholder(),
    Object? subsection = const $CopyWithPlaceholder(),
    Object? citation = const $CopyWithPlaceholder(),
    Object? title = const $CopyWithPlaceholder(),
    Object? chapter = const $CopyWithPlaceholder(),
    Object? excerpt = const $CopyWithPlaceholder(),
    Object? matchedTerms = const $CopyWithPlaceholder(),
    Object? score = const $CopyWithPlaceholder(),
    Object? source_ = const $CopyWithPlaceholder(),
  }) {
    return LegalHit(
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
      excerpt: excerpt == const $CopyWithPlaceholder()
          ? _value.excerpt
          // ignore: cast_nullable_to_non_nullable
          : excerpt as String,
      matchedTerms: matchedTerms == const $CopyWithPlaceholder()
          ? _value.matchedTerms
          // ignore: cast_nullable_to_non_nullable
          : matchedTerms as List<String>,
      score: score == const $CopyWithPlaceholder()
          ? _value.score
          // ignore: cast_nullable_to_non_nullable
          : score as num,
      source_: source_ == const $CopyWithPlaceholder()
          ? _value.source_
          // ignore: cast_nullable_to_non_nullable
          : source_ as LegalHitSource,
    );
  }
}

extension $LegalHitCopyWith on LegalHit {
  /// Returns a callable class that can be used as follows: `instanceOfLegalHit.copyWith(...)` or like so:`instanceOfLegalHit.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$LegalHitCWProxy get copyWith => _$LegalHitCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LegalHit _$LegalHitFromJson(Map<String, dynamic> json) =>
    $checkedCreate('LegalHit', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'act',
          'section',
          'subsection',
          'citation',
          'title',
          'chapter',
          'excerpt',
          'matchedTerms',
          'score',
          'source',
        ],
      );
      final val = LegalHit(
        act: $checkedConvert('act', (v) => v as String),
        section: $checkedConvert('section', (v) => v as String),
        subsection: $checkedConvert('subsection', (v) => v as String?),
        citation: $checkedConvert('citation', (v) => v as String),
        title: $checkedConvert('title', (v) => v as String),
        chapter: $checkedConvert('chapter', (v) => v as String?),
        excerpt: $checkedConvert('excerpt', (v) => v as String),
        matchedTerms: $checkedConvert(
          'matchedTerms',
          (v) => (v as List<dynamic>).map((e) => e as String).toList(),
        ),
        score: $checkedConvert('score', (v) => v as num),
        source_: $checkedConvert(
          'source',
          (v) => LegalHitSource.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    }, fieldKeyMap: const {'source_': 'source'});

Map<String, dynamic> _$LegalHitToJson(LegalHit instance) => <String, dynamic>{
  'act': instance.act,
  'section': instance.section,
  'subsection': instance.subsection,
  'citation': instance.citation,
  'title': instance.title,
  'chapter': instance.chapter,
  'excerpt': instance.excerpt,
  'matchedTerms': instance.matchedTerms,
  'score': instance.score,
  'source': instance.source_.toJson(),
};
