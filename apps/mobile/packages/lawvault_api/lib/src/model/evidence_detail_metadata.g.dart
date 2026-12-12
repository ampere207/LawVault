// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'evidence_detail_metadata.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$EvidenceDetailMetadataCWProxy {
  EvidenceDetailMetadata capturedAt(TimeClaim? capturedAt);

  EvidenceDetailMetadata receivedAt(TimeClaim receivedAt);

  EvidenceDetailMetadata location(EvidenceDetailMetadataLocation? location);

  EvidenceDetailMetadata missingFields(List<String> missingFields);

  EvidenceDetailMetadata userNotes(String? userNotes);

  EvidenceDetailMetadata contentType(
    EvidenceDetailMetadataContentType contentType,
  );

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `EvidenceDetailMetadata(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// EvidenceDetailMetadata(...).copyWith(id: 12, name: "My name")
  /// ````
  EvidenceDetailMetadata call({
    TimeClaim? capturedAt,
    TimeClaim receivedAt,
    EvidenceDetailMetadataLocation? location,
    List<String> missingFields,
    String? userNotes,
    EvidenceDetailMetadataContentType contentType,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfEvidenceDetailMetadata.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfEvidenceDetailMetadata.copyWith.fieldName(...)`
class _$EvidenceDetailMetadataCWProxyImpl
    implements _$EvidenceDetailMetadataCWProxy {
  const _$EvidenceDetailMetadataCWProxyImpl(this._value);

  final EvidenceDetailMetadata _value;

  @override
  EvidenceDetailMetadata capturedAt(TimeClaim? capturedAt) =>
      this(capturedAt: capturedAt);

  @override
  EvidenceDetailMetadata receivedAt(TimeClaim receivedAt) =>
      this(receivedAt: receivedAt);

  @override
  EvidenceDetailMetadata location(EvidenceDetailMetadataLocation? location) =>
      this(location: location);

  @override
  EvidenceDetailMetadata missingFields(List<String> missingFields) =>
      this(missingFields: missingFields);

  @override
  EvidenceDetailMetadata userNotes(String? userNotes) =>
      this(userNotes: userNotes);

  @override
  EvidenceDetailMetadata contentType(
    EvidenceDetailMetadataContentType contentType,
  ) => this(contentType: contentType);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `EvidenceDetailMetadata(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// EvidenceDetailMetadata(...).copyWith(id: 12, name: "My name")
  /// ````
  EvidenceDetailMetadata call({
    Object? capturedAt = const $CopyWithPlaceholder(),
    Object? receivedAt = const $CopyWithPlaceholder(),
    Object? location = const $CopyWithPlaceholder(),
    Object? missingFields = const $CopyWithPlaceholder(),
    Object? userNotes = const $CopyWithPlaceholder(),
    Object? contentType = const $CopyWithPlaceholder(),
  }) {
    return EvidenceDetailMetadata(
      capturedAt: capturedAt == const $CopyWithPlaceholder()
          ? _value.capturedAt
          // ignore: cast_nullable_to_non_nullable
          : capturedAt as TimeClaim?,
      receivedAt: receivedAt == const $CopyWithPlaceholder()
          ? _value.receivedAt
          // ignore: cast_nullable_to_non_nullable
          : receivedAt as TimeClaim,
      location: location == const $CopyWithPlaceholder()
          ? _value.location
          // ignore: cast_nullable_to_non_nullable
          : location as EvidenceDetailMetadataLocation?,
      missingFields: missingFields == const $CopyWithPlaceholder()
          ? _value.missingFields
          // ignore: cast_nullable_to_non_nullable
          : missingFields as List<String>,
      userNotes: userNotes == const $CopyWithPlaceholder()
          ? _value.userNotes
          // ignore: cast_nullable_to_non_nullable
          : userNotes as String?,
      contentType: contentType == const $CopyWithPlaceholder()
          ? _value.contentType
          // ignore: cast_nullable_to_non_nullable
          : contentType as EvidenceDetailMetadataContentType,
    );
  }
}

extension $EvidenceDetailMetadataCopyWith on EvidenceDetailMetadata {
  /// Returns a callable class that can be used as follows: `instanceOfEvidenceDetailMetadata.copyWith(...)` or like so:`instanceOfEvidenceDetailMetadata.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$EvidenceDetailMetadataCWProxy get copyWith =>
      _$EvidenceDetailMetadataCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EvidenceDetailMetadata _$EvidenceDetailMetadataFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('EvidenceDetailMetadata', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'capturedAt',
      'receivedAt',
      'location',
      'missingFields',
      'userNotes',
      'contentType',
    ],
  );
  final val = EvidenceDetailMetadata(
    capturedAt: $checkedConvert(
      'capturedAt',
      (v) => v == null ? null : TimeClaim.fromJson(v as Map<String, dynamic>),
    ),
    receivedAt: $checkedConvert(
      'receivedAt',
      (v) => TimeClaim.fromJson(v as Map<String, dynamic>),
    ),
    location: $checkedConvert(
      'location',
      (v) => v == null
          ? null
          : EvidenceDetailMetadataLocation.fromJson(v as Map<String, dynamic>),
    ),
    missingFields: $checkedConvert(
      'missingFields',
      (v) => (v as List<dynamic>).map((e) => e as String).toList(),
    ),
    userNotes: $checkedConvert('userNotes', (v) => v as String?),
    contentType: $checkedConvert(
      'contentType',
      (v) =>
          EvidenceDetailMetadataContentType.fromJson(v as Map<String, dynamic>),
    ),
  );
  return val;
});

Map<String, dynamic> _$EvidenceDetailMetadataToJson(
  EvidenceDetailMetadata instance,
) => <String, dynamic>{
  'capturedAt': instance.capturedAt?.toJson(),
  'receivedAt': instance.receivedAt.toJson(),
  'location': instance.location?.toJson(),
  'missingFields': instance.missingFields,
  'userNotes': instance.userNotes,
  'contentType': instance.contentType.toJson(),
};
