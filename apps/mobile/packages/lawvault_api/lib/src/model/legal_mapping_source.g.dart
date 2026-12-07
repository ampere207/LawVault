// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'legal_mapping_source.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$LegalMappingSourceCWProxy {
  LegalMappingSource sourceKey(String sourceKey);

  LegalMappingSource versionNote(String versionNote);

  LegalMappingSource fileSha256(String fileSha256);

  LegalMappingSource sourceUrl(String sourceUrl);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `LegalMappingSource(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// LegalMappingSource(...).copyWith(id: 12, name: "My name")
  /// ````
  LegalMappingSource call({
    String sourceKey,
    String versionNote,
    String fileSha256,
    String sourceUrl,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfLegalMappingSource.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfLegalMappingSource.copyWith.fieldName(...)`
class _$LegalMappingSourceCWProxyImpl implements _$LegalMappingSourceCWProxy {
  const _$LegalMappingSourceCWProxyImpl(this._value);

  final LegalMappingSource _value;

  @override
  LegalMappingSource sourceKey(String sourceKey) => this(sourceKey: sourceKey);

  @override
  LegalMappingSource versionNote(String versionNote) =>
      this(versionNote: versionNote);

  @override
  LegalMappingSource fileSha256(String fileSha256) =>
      this(fileSha256: fileSha256);

  @override
  LegalMappingSource sourceUrl(String sourceUrl) => this(sourceUrl: sourceUrl);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `LegalMappingSource(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// LegalMappingSource(...).copyWith(id: 12, name: "My name")
  /// ````
  LegalMappingSource call({
    Object? sourceKey = const $CopyWithPlaceholder(),
    Object? versionNote = const $CopyWithPlaceholder(),
    Object? fileSha256 = const $CopyWithPlaceholder(),
    Object? sourceUrl = const $CopyWithPlaceholder(),
  }) {
    return LegalMappingSource(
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

extension $LegalMappingSourceCopyWith on LegalMappingSource {
  /// Returns a callable class that can be used as follows: `instanceOfLegalMappingSource.copyWith(...)` or like so:`instanceOfLegalMappingSource.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$LegalMappingSourceCWProxy get copyWith =>
      _$LegalMappingSourceCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LegalMappingSource _$LegalMappingSourceFromJson(Map<String, dynamic> json) =>
    $checkedCreate('LegalMappingSource', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'sourceKey',
          'versionNote',
          'fileSha256',
          'sourceUrl',
        ],
      );
      final val = LegalMappingSource(
        sourceKey: $checkedConvert('sourceKey', (v) => v as String),
        versionNote: $checkedConvert('versionNote', (v) => v as String),
        fileSha256: $checkedConvert('fileSha256', (v) => v as String),
        sourceUrl: $checkedConvert('sourceUrl', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$LegalMappingSourceToJson(LegalMappingSource instance) =>
    <String, dynamic>{
      'sourceKey': instance.sourceKey,
      'versionNote': instance.versionNote,
      'fileSha256': instance.fileSha256,
      'sourceUrl': instance.sourceUrl,
    };
