// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'case_map_no_location_inner.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CaseMapNoLocationInnerCWProxy {
  CaseMapNoLocationInner evidenceId(String evidenceId);

  CaseMapNoLocationInner code(String code);

  CaseMapNoLocationInner title(String title);

  CaseMapNoLocationInner mediaType(MediaType mediaType);

  CaseMapNoLocationInner receivedAt(DateTime receivedAt);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CaseMapNoLocationInner(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CaseMapNoLocationInner(...).copyWith(id: 12, name: "My name")
  /// ````
  CaseMapNoLocationInner call({
    String evidenceId,
    String code,
    String title,
    MediaType mediaType,
    DateTime receivedAt,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCaseMapNoLocationInner.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCaseMapNoLocationInner.copyWith.fieldName(...)`
class _$CaseMapNoLocationInnerCWProxyImpl
    implements _$CaseMapNoLocationInnerCWProxy {
  const _$CaseMapNoLocationInnerCWProxyImpl(this._value);

  final CaseMapNoLocationInner _value;

  @override
  CaseMapNoLocationInner evidenceId(String evidenceId) =>
      this(evidenceId: evidenceId);

  @override
  CaseMapNoLocationInner code(String code) => this(code: code);

  @override
  CaseMapNoLocationInner title(String title) => this(title: title);

  @override
  CaseMapNoLocationInner mediaType(MediaType mediaType) =>
      this(mediaType: mediaType);

  @override
  CaseMapNoLocationInner receivedAt(DateTime receivedAt) =>
      this(receivedAt: receivedAt);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CaseMapNoLocationInner(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CaseMapNoLocationInner(...).copyWith(id: 12, name: "My name")
  /// ````
  CaseMapNoLocationInner call({
    Object? evidenceId = const $CopyWithPlaceholder(),
    Object? code = const $CopyWithPlaceholder(),
    Object? title = const $CopyWithPlaceholder(),
    Object? mediaType = const $CopyWithPlaceholder(),
    Object? receivedAt = const $CopyWithPlaceholder(),
  }) {
    return CaseMapNoLocationInner(
      evidenceId: evidenceId == const $CopyWithPlaceholder()
          ? _value.evidenceId
          // ignore: cast_nullable_to_non_nullable
          : evidenceId as String,
      code: code == const $CopyWithPlaceholder()
          ? _value.code
          // ignore: cast_nullable_to_non_nullable
          : code as String,
      title: title == const $CopyWithPlaceholder()
          ? _value.title
          // ignore: cast_nullable_to_non_nullable
          : title as String,
      mediaType: mediaType == const $CopyWithPlaceholder()
          ? _value.mediaType
          // ignore: cast_nullable_to_non_nullable
          : mediaType as MediaType,
      receivedAt: receivedAt == const $CopyWithPlaceholder()
          ? _value.receivedAt
          // ignore: cast_nullable_to_non_nullable
          : receivedAt as DateTime,
    );
  }
}

extension $CaseMapNoLocationInnerCopyWith on CaseMapNoLocationInner {
  /// Returns a callable class that can be used as follows: `instanceOfCaseMapNoLocationInner.copyWith(...)` or like so:`instanceOfCaseMapNoLocationInner.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CaseMapNoLocationInnerCWProxy get copyWith =>
      _$CaseMapNoLocationInnerCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CaseMapNoLocationInner _$CaseMapNoLocationInnerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CaseMapNoLocationInner', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'evidenceId',
      'code',
      'title',
      'mediaType',
      'receivedAt',
    ],
  );
  final val = CaseMapNoLocationInner(
    evidenceId: $checkedConvert('evidenceId', (v) => v as String),
    code: $checkedConvert('code', (v) => v as String),
    title: $checkedConvert('title', (v) => v as String),
    mediaType: $checkedConvert(
      'mediaType',
      (v) => $enumDecode(_$MediaTypeEnumMap, v),
    ),
    receivedAt: $checkedConvert(
      'receivedAt',
      (v) => DateTime.parse(v as String),
    ),
  );
  return val;
});

Map<String, dynamic> _$CaseMapNoLocationInnerToJson(
  CaseMapNoLocationInner instance,
) => <String, dynamic>{
  'evidenceId': instance.evidenceId,
  'code': instance.code,
  'title': instance.title,
  'mediaType': _$MediaTypeEnumMap[instance.mediaType]!,
  'receivedAt': instance.receivedAt.toIso8601String(),
};

const _$MediaTypeEnumMap = {
  MediaType.IMAGE: 'IMAGE',
  MediaType.VIDEO: 'VIDEO',
  MediaType.AUDIO: 'AUDIO',
  MediaType.DOCUMENT: 'DOCUMENT',
  MediaType.LOG: 'LOG',
  MediaType.IOT: 'IOT',
  MediaType.OTHER: 'OTHER',
};
