// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'capture_manifest_location_any_of.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CaptureManifestLocationAnyOfCWProxy {
  CaptureManifestLocationAnyOf lat(num lat);

  CaptureManifestLocationAnyOf lon(num lon);

  CaptureManifestLocationAnyOf accuracyM(num accuracyM);

  CaptureManifestLocationAnyOf source_(
    CaptureManifestLocationAnyOfSource_Enum source_,
  );

  CaptureManifestLocationAnyOf fixAgeSec(int fixAgeSec);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CaptureManifestLocationAnyOf(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CaptureManifestLocationAnyOf(...).copyWith(id: 12, name: "My name")
  /// ````
  CaptureManifestLocationAnyOf call({
    num lat,
    num lon,
    num accuracyM,
    CaptureManifestLocationAnyOfSource_Enum source_,
    int fixAgeSec,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCaptureManifestLocationAnyOf.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCaptureManifestLocationAnyOf.copyWith.fieldName(...)`
class _$CaptureManifestLocationAnyOfCWProxyImpl
    implements _$CaptureManifestLocationAnyOfCWProxy {
  const _$CaptureManifestLocationAnyOfCWProxyImpl(this._value);

  final CaptureManifestLocationAnyOf _value;

  @override
  CaptureManifestLocationAnyOf lat(num lat) => this(lat: lat);

  @override
  CaptureManifestLocationAnyOf lon(num lon) => this(lon: lon);

  @override
  CaptureManifestLocationAnyOf accuracyM(num accuracyM) =>
      this(accuracyM: accuracyM);

  @override
  CaptureManifestLocationAnyOf source_(
    CaptureManifestLocationAnyOfSource_Enum source_,
  ) => this(source_: source_);

  @override
  CaptureManifestLocationAnyOf fixAgeSec(int fixAgeSec) =>
      this(fixAgeSec: fixAgeSec);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CaptureManifestLocationAnyOf(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CaptureManifestLocationAnyOf(...).copyWith(id: 12, name: "My name")
  /// ````
  CaptureManifestLocationAnyOf call({
    Object? lat = const $CopyWithPlaceholder(),
    Object? lon = const $CopyWithPlaceholder(),
    Object? accuracyM = const $CopyWithPlaceholder(),
    Object? source_ = const $CopyWithPlaceholder(),
    Object? fixAgeSec = const $CopyWithPlaceholder(),
  }) {
    return CaptureManifestLocationAnyOf(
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
          : source_ as CaptureManifestLocationAnyOfSource_Enum,
      fixAgeSec: fixAgeSec == const $CopyWithPlaceholder()
          ? _value.fixAgeSec
          // ignore: cast_nullable_to_non_nullable
          : fixAgeSec as int,
    );
  }
}

extension $CaptureManifestLocationAnyOfCopyWith
    on CaptureManifestLocationAnyOf {
  /// Returns a callable class that can be used as follows: `instanceOfCaptureManifestLocationAnyOf.copyWith(...)` or like so:`instanceOfCaptureManifestLocationAnyOf.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CaptureManifestLocationAnyOfCWProxy get copyWith =>
      _$CaptureManifestLocationAnyOfCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CaptureManifestLocationAnyOf _$CaptureManifestLocationAnyOfFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CaptureManifestLocationAnyOf', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['lat', 'lon', 'accuracyM', 'source', 'fixAgeSec'],
  );
  final val = CaptureManifestLocationAnyOf(
    lat: $checkedConvert('lat', (v) => v as num),
    lon: $checkedConvert('lon', (v) => v as num),
    accuracyM: $checkedConvert('accuracyM', (v) => v as num),
    source_: $checkedConvert(
      'source',
      (v) => $enumDecode(_$CaptureManifestLocationAnyOfSource_EnumEnumMap, v),
    ),
    fixAgeSec: $checkedConvert('fixAgeSec', (v) => (v as num).toInt()),
  );
  return val;
}, fieldKeyMap: const {'source_': 'source'});

Map<String, dynamic> _$CaptureManifestLocationAnyOfToJson(
  CaptureManifestLocationAnyOf instance,
) => <String, dynamic>{
  'lat': instance.lat,
  'lon': instance.lon,
  'accuracyM': instance.accuracyM,
  'source': _$CaptureManifestLocationAnyOfSource_EnumEnumMap[instance.source_]!,
  'fixAgeSec': instance.fixAgeSec,
};

const _$CaptureManifestLocationAnyOfSource_EnumEnumMap = {
  CaptureManifestLocationAnyOfSource_Enum.GPS: 'GPS',
  CaptureManifestLocationAnyOfSource_Enum.NETWORK: 'NETWORK',
};
