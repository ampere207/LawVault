// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'legal_source.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$LegalSourceCWProxy {
  LegalSource key(String key);

  LegalSource act(String act);

  LegalSource title(String title);

  LegalSource sourceUrl(String sourceUrl);

  LegalSource fileSha256(String fileSha256);

  LegalSource versionNote(String versionNote);

  LegalSource retrievedAt(DateTime retrievedAt);

  LegalSource ingestedAt(DateTime ingestedAt);

  LegalSource sectionCount(int sectionCount);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `LegalSource(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// LegalSource(...).copyWith(id: 12, name: "My name")
  /// ````
  LegalSource call({
    String key,
    String act,
    String title,
    String sourceUrl,
    String fileSha256,
    String versionNote,
    DateTime retrievedAt,
    DateTime ingestedAt,
    int sectionCount,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfLegalSource.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfLegalSource.copyWith.fieldName(...)`
class _$LegalSourceCWProxyImpl implements _$LegalSourceCWProxy {
  const _$LegalSourceCWProxyImpl(this._value);

  final LegalSource _value;

  @override
  LegalSource key(String key) => this(key: key);

  @override
  LegalSource act(String act) => this(act: act);

  @override
  LegalSource title(String title) => this(title: title);

  @override
  LegalSource sourceUrl(String sourceUrl) => this(sourceUrl: sourceUrl);

  @override
  LegalSource fileSha256(String fileSha256) => this(fileSha256: fileSha256);

  @override
  LegalSource versionNote(String versionNote) => this(versionNote: versionNote);

  @override
  LegalSource retrievedAt(DateTime retrievedAt) =>
      this(retrievedAt: retrievedAt);

  @override
  LegalSource ingestedAt(DateTime ingestedAt) => this(ingestedAt: ingestedAt);

  @override
  LegalSource sectionCount(int sectionCount) =>
      this(sectionCount: sectionCount);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `LegalSource(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// LegalSource(...).copyWith(id: 12, name: "My name")
  /// ````
  LegalSource call({
    Object? key = const $CopyWithPlaceholder(),
    Object? act = const $CopyWithPlaceholder(),
    Object? title = const $CopyWithPlaceholder(),
    Object? sourceUrl = const $CopyWithPlaceholder(),
    Object? fileSha256 = const $CopyWithPlaceholder(),
    Object? versionNote = const $CopyWithPlaceholder(),
    Object? retrievedAt = const $CopyWithPlaceholder(),
    Object? ingestedAt = const $CopyWithPlaceholder(),
    Object? sectionCount = const $CopyWithPlaceholder(),
  }) {
    return LegalSource(
      key: key == const $CopyWithPlaceholder()
          ? _value.key
          // ignore: cast_nullable_to_non_nullable
          : key as String,
      act: act == const $CopyWithPlaceholder()
          ? _value.act
          // ignore: cast_nullable_to_non_nullable
          : act as String,
      title: title == const $CopyWithPlaceholder()
          ? _value.title
          // ignore: cast_nullable_to_non_nullable
          : title as String,
      sourceUrl: sourceUrl == const $CopyWithPlaceholder()
          ? _value.sourceUrl
          // ignore: cast_nullable_to_non_nullable
          : sourceUrl as String,
      fileSha256: fileSha256 == const $CopyWithPlaceholder()
          ? _value.fileSha256
          // ignore: cast_nullable_to_non_nullable
          : fileSha256 as String,
      versionNote: versionNote == const $CopyWithPlaceholder()
          ? _value.versionNote
          // ignore: cast_nullable_to_non_nullable
          : versionNote as String,
      retrievedAt: retrievedAt == const $CopyWithPlaceholder()
          ? _value.retrievedAt
          // ignore: cast_nullable_to_non_nullable
          : retrievedAt as DateTime,
      ingestedAt: ingestedAt == const $CopyWithPlaceholder()
          ? _value.ingestedAt
          // ignore: cast_nullable_to_non_nullable
          : ingestedAt as DateTime,
      sectionCount: sectionCount == const $CopyWithPlaceholder()
          ? _value.sectionCount
          // ignore: cast_nullable_to_non_nullable
          : sectionCount as int,
    );
  }
}

extension $LegalSourceCopyWith on LegalSource {
  /// Returns a callable class that can be used as follows: `instanceOfLegalSource.copyWith(...)` or like so:`instanceOfLegalSource.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$LegalSourceCWProxy get copyWith => _$LegalSourceCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LegalSource _$LegalSourceFromJson(Map<String, dynamic> json) => $checkedCreate(
  'LegalSource',
  json,
  ($checkedConvert) {
    $checkKeys(
      json,
      requiredKeys: const [
        'key',
        'act',
        'title',
        'sourceUrl',
        'fileSha256',
        'versionNote',
        'retrievedAt',
        'ingestedAt',
        'sectionCount',
      ],
    );
    final val = LegalSource(
      key: $checkedConvert('key', (v) => v as String),
      act: $checkedConvert('act', (v) => v as String),
      title: $checkedConvert('title', (v) => v as String),
      sourceUrl: $checkedConvert('sourceUrl', (v) => v as String),
      fileSha256: $checkedConvert('fileSha256', (v) => v as String),
      versionNote: $checkedConvert('versionNote', (v) => v as String),
      retrievedAt: $checkedConvert(
        'retrievedAt',
        (v) => DateTime.parse(v as String),
      ),
      ingestedAt: $checkedConvert(
        'ingestedAt',
        (v) => DateTime.parse(v as String),
      ),
      sectionCount: $checkedConvert('sectionCount', (v) => (v as num).toInt()),
    );
    return val;
  },
);

Map<String, dynamic> _$LegalSourceToJson(LegalSource instance) =>
    <String, dynamic>{
      'key': instance.key,
      'act': instance.act,
      'title': instance.title,
      'sourceUrl': instance.sourceUrl,
      'fileSha256': instance.fileSha256,
      'versionNote': instance.versionNote,
      'retrievedAt': instance.retrievedAt.toIso8601String(),
      'ingestedAt': instance.ingestedAt.toIso8601String(),
      'sectionCount': instance.sectionCount,
    };
