// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'legal_hit_source.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$LegalHitSourceCWProxy {
  LegalHitSource sourceKey(String sourceKey);

  LegalHitSource versionNote(String versionNote);

  LegalHitSource fileSha256(String fileSha256);

  LegalHitSource sourceUrl(String sourceUrl);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `LegalHitSource(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// LegalHitSource(...).copyWith(id: 12, name: "My name")
  /// ````
  LegalHitSource call({
    String sourceKey,
    String versionNote,
    String fileSha256,
    String sourceUrl,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfLegalHitSource.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfLegalHitSource.copyWith.fieldName(...)`
class _$LegalHitSourceCWProxyImpl implements _$LegalHitSourceCWProxy {
  const _$LegalHitSourceCWProxyImpl(this._value);

  final LegalHitSource _value;

  @override
  LegalHitSource sourceKey(String sourceKey) => this(sourceKey: sourceKey);

  @override
  LegalHitSource versionNote(String versionNote) =>
      this(versionNote: versionNote);

  @override
  LegalHitSource fileSha256(String fileSha256) => this(fileSha256: fileSha256);

  @override
  LegalHitSource sourceUrl(String sourceUrl) => this(sourceUrl: sourceUrl);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `LegalHitSource(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// LegalHitSource(...).copyWith(id: 12, name: "My name")
  /// ````
  LegalHitSource call({
    Object? sourceKey = const $CopyWithPlaceholder(),
    Object? versionNote = const $CopyWithPlaceholder(),
    Object? fileSha256 = const $CopyWithPlaceholder(),
    Object? sourceUrl = const $CopyWithPlaceholder(),
  }) {
    return LegalHitSource(
      sourceKey: sourceKey == const $CopyWithPlaceholder()
          ? _value.sourceKey
          // ignore: cast_nullable_to_non_nullable
          : sourceKey as String,
      versionNote: versionNote == const $CopyWithPlaceholder()
          ? _value.versionNote
          // ignore: cast_nullable_to_non_nullable
          : versionNote as String,
      fileSha256: fileSha256 == const $CopyWithPlaceholder()
          ? _value.fileSha256
          // ignore: cast_nullable_to_non_nullable
          : fileSha256 as String,
      sourceUrl: sourceUrl == const $CopyWithPlaceholder()
          ? _value.sourceUrl
          // ignore: cast_nullable_to_non_nullable
          : sourceUrl as String,
    );
  }
}

extension $LegalHitSourceCopyWith on LegalHitSource {
  /// Returns a callable class that can be used as follows: `instanceOfLegalHitSource.copyWith(...)` or like so:`instanceOfLegalHitSource.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$LegalHitSourceCWProxy get copyWith => _$LegalHitSourceCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LegalHitSource _$LegalHitSourceFromJson(Map<String, dynamic> json) =>
    $checkedCreate('LegalHitSource', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'sourceKey',
          'versionNote',
          'fileSha256',
          'sourceUrl',
        ],
      );
      final val = LegalHitSource(
        sourceKey: $checkedConvert('sourceKey', (v) => v as String),
        versionNote: $checkedConvert('versionNote', (v) => v as String),
        fileSha256: $checkedConvert('fileSha256', (v) => v as String),
        sourceUrl: $checkedConvert('sourceUrl', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$LegalHitSourceToJson(LegalHitSource instance) =>
    <String, dynamic>{
      'sourceKey': instance.sourceKey,
      'versionNote': instance.versionNote,
      'fileSha256': instance.fileSha256,
      'sourceUrl': instance.sourceUrl,
    };
