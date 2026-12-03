// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'capture_manifest_location.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CaptureManifestLocationCWProxy {
  CaptureManifestLocation lat(num lat);

  CaptureManifestLocation lon(num lon);

  CaptureManifestLocation accuracyM(num accuracyM);

  CaptureManifestLocation source_(CaptureManifestLocationSource_Enum source_);

  CaptureManifestLocation fixAgeSec(int fixAgeSec);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CaptureManifestLocation(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CaptureManifestLocation(...).copyWith(id: 12, name: "My name")
  /// ````
  CaptureManifestLocation call({
    num lat,
    num lon,
    num accuracyM,
    CaptureManifestLocationSource_Enum source_,
    int fixAgeSec,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCaptureManifestLocation.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCaptureManifestLocation.copyWith.fieldName(...)`
class _$CaptureManifestLocationCWProxyImpl
    implements _$CaptureManifestLocationCWProxy {
  const _$CaptureManifestLocationCWProxyImpl(this._value);

  final CaptureManifestLocation _value;

  @override
  CaptureManifestLocation lat(num lat) => this(lat: lat);

  @override
  CaptureManifestLocation lon(num lon) => this(lon: lon);

  @override
  CaptureManifestLocation accuracyM(num accuracyM) =>
      this(accuracyM: accuracyM);

  @override
  CaptureManifestLocation source_(CaptureManifestLocationSource_Enum source_) =>
      this(source_: source_);

  @override
  CaptureManifestLocation fixAgeSec(int fixAgeSec) =>
      this(fixAgeSec: fixAgeSec);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CaptureManifestLocation(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CaptureManifestLocation(...).copyWith(id: 12, name: "My name")
  /// ````
  CaptureManifestLocation call({
    Object? lat = const $CopyWithPlaceholder(),
    Object? lon = const $CopyWithPlaceholder(),
    Object? accuracyM = const $CopyWithPlaceholder(),
    Object? source_ = const $CopyWithPlaceholder(),
    Object? fixAgeSec = const $CopyWithPlaceholder(),
  }) {
    return CaptureManifestLocation(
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
          : accuracyM as num,
      source_: source_ == const $CopyWithPlaceholder()
          ? _value.source_
          // ignore: cast_nullable_to_non_nullable
          : source_ as CaptureManifestLocationSource_Enum,
      fixAgeSec: fixAgeSec == const $CopyWithPlaceholder()
          ? _value.fixAgeSec
          // ignore: cast_nullable_to_non_nullable
          : fixAgeSec as int,
    );
  }
}

extension $CaptureManifestLocationCopyWith on CaptureManifestLocation {
  /// Returns a callable class that can be used as follows: `instanceOfCaptureManifestLocation.copyWith(...)` or like so:`instanceOfCaptureManifestLocation.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CaptureManifestLocationCWProxy get copyWith =>
      _$CaptureManifestLocationCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CaptureManifestLocation _$CaptureManifestLocationFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CaptureManifestLocation', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['lat', 'lon', 'accuracyM', 'source', 'fixAgeSec'],
  );
  final val = CaptureManifestLocation(
    lat: $checkedConvert('lat', (v) => v as num),
    lon: $checkedConvert('lon', (v) => v as num),
    accuracyM: $checkedConvert('accuracyM', (v) => v as num),
    source_: $checkedConvert(
      'source',
      (v) => $enumDecode(_$CaptureManifestLocationSource_EnumEnumMap, v),
    ),
    fixAgeSec: $checkedConvert('fixAgeSec', (v) => (v as num).toInt()),
  );
  return val;
}, fieldKeyMap: const {'source_': 'source'});

Map<String, dynamic> _$CaptureManifestLocationToJson(
  CaptureManifestLocation instance,
) => <String, dynamic>{
  'lat': instance.lat,
  'lon': instance.lon,
  'accuracyM': instance.accuracyM,
  'source': _$CaptureManifestLocationSource_EnumEnumMap[instance.source_]!,
  'fixAgeSec': instance.fixAgeSec,
};

const _$CaptureManifestLocationSource_EnumEnumMap = {
  CaptureManifestLocationSource_Enum.NONE: 'NONE',
};
