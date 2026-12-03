// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'evidence_detail_metadata_location.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$EvidenceDetailMetadataLocationCWProxy {
  EvidenceDetailMetadataLocation lat(num lat);

  EvidenceDetailMetadataLocation lon(num lon);

  EvidenceDetailMetadataLocation accuracyM(num? accuracyM);

  EvidenceDetailMetadataLocation source_(
    EvidenceDetailMetadataLocationSource_Enum source_,
  );

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `EvidenceDetailMetadataLocation(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// EvidenceDetailMetadataLocation(...).copyWith(id: 12, name: "My name")
  /// ````
  EvidenceDetailMetadataLocation call({
    num lat,
    num lon,
    num? accuracyM,
    EvidenceDetailMetadataLocationSource_Enum source_,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfEvidenceDetailMetadataLocation.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfEvidenceDetailMetadataLocation.copyWith.fieldName(...)`
class _$EvidenceDetailMetadataLocationCWProxyImpl
    implements _$EvidenceDetailMetadataLocationCWProxy {
  const _$EvidenceDetailMetadataLocationCWProxyImpl(this._value);

  final EvidenceDetailMetadataLocation _value;

  @override
  EvidenceDetailMetadataLocation lat(num lat) => this(lat: lat);

  @override
  EvidenceDetailMetadataLocation lon(num lon) => this(lon: lon);

  @override
  EvidenceDetailMetadataLocation accuracyM(num? accuracyM) =>
      this(accuracyM: accuracyM);

  @override
  EvidenceDetailMetadataLocation source_(
    EvidenceDetailMetadataLocationSource_Enum source_,
  ) => this(source_: source_);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `EvidenceDetailMetadataLocation(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// EvidenceDetailMetadataLocation(...).copyWith(id: 12, name: "My name")
  /// ````
  EvidenceDetailMetadataLocation call({
    Object? lat = const $CopyWithPlaceholder(),
    Object? lon = const $CopyWithPlaceholder(),
    Object? accuracyM = const $CopyWithPlaceholder(),
    Object? source_ = const $CopyWithPlaceholder(),
  }) {
    return EvidenceDetailMetadataLocation(
      lat: lat == const $CopyWithPlaceholder()
          ? _value.lat
          // ignore: cast_nullable_to_non_nullable
          : lat as num,
      lon: lon == const $CopyWithPlaceholder()
          ? _value.lon
          // ignore: cast_nullable_to_non_nullable
          : lon as num,
      accuracyM: accuracyM == const $CopyWithPlaceholder()
          ? _value.accuracyM
          // ignore: cast_nullable_to_non_nullable
          : accuracyM as num?,
      source_: source_ == const $CopyWithPlaceholder()
          ? _value.source_
          // ignore: cast_nullable_to_non_nullable
          : source_ as EvidenceDetailMetadataLocationSource_Enum,
    );
  }
}

extension $EvidenceDetailMetadataLocationCopyWith
    on EvidenceDetailMetadataLocation {
  /// Returns a callable class that can be used as follows: `instanceOfEvidenceDetailMetadataLocation.copyWith(...)` or like so:`instanceOfEvidenceDetailMetadataLocation.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$EvidenceDetailMetadataLocationCWProxy get copyWith =>
      _$EvidenceDetailMetadataLocationCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EvidenceDetailMetadataLocation _$EvidenceDetailMetadataLocationFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('EvidenceDetailMetadataLocation', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['lat', 'lon', 'accuracyM', 'source']);
  final val = EvidenceDetailMetadataLocation(
    lat: $checkedConvert('lat', (v) => v as num),
    lon: $checkedConvert('lon', (v) => v as num),
    accuracyM: $checkedConvert('accuracyM', (v) => v as num?),
    source_: $checkedConvert(
      'source',
      (v) => $enumDecode(_$EvidenceDetailMetadataLocationSource_EnumEnumMap, v),
    ),
  );
  return val;
}, fieldKeyMap: const {'source_': 'source'});

Map<String, dynamic> _$EvidenceDetailMetadataLocationToJson(
  EvidenceDetailMetadataLocation instance,
) => <String, dynamic>{
  'lat': instance.lat,
  'lon': instance.lon,
  'accuracyM': instance.accuracyM,
  'source':
      _$EvidenceDetailMetadataLocationSource_EnumEnumMap[instance.source_]!,
};

const _$EvidenceDetailMetadataLocationSource_EnumEnumMap = {
  EvidenceDetailMetadataLocationSource_Enum.GPS: 'GPS',
  EvidenceDetailMetadataLocationSource_Enum.NETWORK: 'NETWORK',
  EvidenceDetailMetadataLocationSource_Enum.MANUAL: 'MANUAL',
  EvidenceDetailMetadataLocationSource_Enum.EXIF: 'EXIF',
  EvidenceDetailMetadataLocationSource_Enum.NONE: 'NONE',
};
