// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'map_point.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MapPointCWProxy {
  MapPoint evidenceId(String evidenceId);

  MapPoint code(String code);

  MapPoint title(String title);

  MapPoint mediaType(MediaType mediaType);

  MapPoint integrity(IntegrityState integrity);

  MapPoint lat(num lat);

  MapPoint lon(num lon);

  MapPoint accuracyM(num? accuracyM);

  MapPoint locationSource(LocationSource locationSource);

  MapPoint capturedAt(DateTime? capturedAt);

  MapPoint capturedAtSource(TimeSource? capturedAtSource);

  MapPoint receivedAt(DateTime receivedAt);

  MapPoint collector(PersonRef? collector);

  MapPoint deviceId(String? deviceId);

  MapPoint taskId(String? taskId);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MapPoint(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MapPoint(...).copyWith(id: 12, name: "My name")
  /// ````
  MapPoint call({
    String evidenceId,
    String code,
    String title,
    MediaType mediaType,
    IntegrityState integrity,
    num lat,
    num lon,
    num? accuracyM,
    LocationSource locationSource,
    DateTime? capturedAt,
    TimeSource? capturedAtSource,
    DateTime receivedAt,
    PersonRef? collector,
    String? deviceId,
    String? taskId,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfMapPoint.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfMapPoint.copyWith.fieldName(...)`
class _$MapPointCWProxyImpl implements _$MapPointCWProxy {
  const _$MapPointCWProxyImpl(this._value);

  final MapPoint _value;

  @override
  MapPoint evidenceId(String evidenceId) => this(evidenceId: evidenceId);

  @override
  MapPoint code(String code) => this(code: code);

  @override
  MapPoint title(String title) => this(title: title);

  @override
  MapPoint mediaType(MediaType mediaType) => this(mediaType: mediaType);

  @override
  MapPoint integrity(IntegrityState integrity) => this(integrity: integrity);

  @override
  MapPoint lat(num lat) => this(lat: lat);

  @override
  MapPoint lon(num lon) => this(lon: lon);

  @override
  MapPoint accuracyM(num? accuracyM) => this(accuracyM: accuracyM);

  @override
  MapPoint locationSource(LocationSource locationSource) =>
      this(locationSource: locationSource);

  @override
  MapPoint capturedAt(DateTime? capturedAt) => this(capturedAt: capturedAt);

  @override
  MapPoint capturedAtSource(TimeSource? capturedAtSource) =>
      this(capturedAtSource: capturedAtSource);

  @override
  MapPoint receivedAt(DateTime receivedAt) => this(receivedAt: receivedAt);

  @override
  MapPoint collector(PersonRef? collector) => this(collector: collector);

  @override
  MapPoint deviceId(String? deviceId) => this(deviceId: deviceId);

  @override
  MapPoint taskId(String? taskId) => this(taskId: taskId);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MapPoint(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MapPoint(...).copyWith(id: 12, name: "My name")
  /// ````
  MapPoint call({
    Object? evidenceId = const $CopyWithPlaceholder(),
    Object? code = const $CopyWithPlaceholder(),
    Object? title = const $CopyWithPlaceholder(),
    Object? mediaType = const $CopyWithPlaceholder(),
    Object? integrity = const $CopyWithPlaceholder(),
    Object? lat = const $CopyWithPlaceholder(),
    Object? lon = const $CopyWithPlaceholder(),
    Object? accuracyM = const $CopyWithPlaceholder(),
    Object? locationSource = const $CopyWithPlaceholder(),
    Object? capturedAt = const $CopyWithPlaceholder(),
    Object? capturedAtSource = const $CopyWithPlaceholder(),
    Object? receivedAt = const $CopyWithPlaceholder(),
    Object? collector = const $CopyWithPlaceholder(),
    Object? deviceId = const $CopyWithPlaceholder(),
    Object? taskId = const $CopyWithPlaceholder(),
  }) {
    return MapPoint(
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
      integrity: integrity == const $CopyWithPlaceholder()
          ? _value.integrity
          // ignore: cast_nullable_to_non_nullable
          : integrity as IntegrityState,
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
      locationSource: locationSource == const $CopyWithPlaceholder()
          ? _value.locationSource
          // ignore: cast_nullable_to_non_nullable
          : locationSource as LocationSource,
      capturedAt: capturedAt == const $CopyWithPlaceholder()
          ? _value.capturedAt
          // ignore: cast_nullable_to_non_nullable
          : capturedAt as DateTime?,
      capturedAtSource: capturedAtSource == const $CopyWithPlaceholder()
          ? _value.capturedAtSource
          // ignore: cast_nullable_to_non_nullable
          : capturedAtSource as TimeSource?,
      receivedAt: receivedAt == const $CopyWithPlaceholder()
          ? _value.receivedAt
          // ignore: cast_nullable_to_non_nullable
          : receivedAt as DateTime,
      collector: collector == const $CopyWithPlaceholder()
          ? _value.collector
          // ignore: cast_nullable_to_non_nullable
          : collector as PersonRef?,
      deviceId: deviceId == const $CopyWithPlaceholder()
          ? _value.deviceId
          // ignore: cast_nullable_to_non_nullable
          : deviceId as String?,
      taskId: taskId == const $CopyWithPlaceholder()
          ? _value.taskId
          // ignore: cast_nullable_to_non_nullable
          : taskId as String?,
    );
  }
}

extension $MapPointCopyWith on MapPoint {
  /// Returns a callable class that can be used as follows: `instanceOfMapPoint.copyWith(...)` or like so:`instanceOfMapPoint.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MapPointCWProxy get copyWith => _$MapPointCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MapPoint _$MapPointFromJson(Map<String, dynamic> json) =>
    $checkedCreate('MapPoint', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'evidenceId',
          'code',
          'title',
          'mediaType',
          'integrity',
          'lat',
          'lon',
          'accuracyM',
          'locationSource',
          'capturedAt',
          'capturedAtSource',
          'receivedAt',
          'collector',
          'deviceId',
          'taskId',
        ],
      );
      final val = MapPoint(
        evidenceId: $checkedConvert('evidenceId', (v) => v as String),
        code: $checkedConvert('code', (v) => v as String),
        title: $checkedConvert('title', (v) => v as String),
        mediaType: $checkedConvert(
          'mediaType',
          (v) => $enumDecode(_$MediaTypeEnumMap, v),
        ),
        integrity: $checkedConvert(
          'integrity',
          (v) => $enumDecode(_$IntegrityStateEnumMap, v),
        ),
        lat: $checkedConvert('lat', (v) => v as num),
        lon: $checkedConvert('lon', (v) => v as num),
        accuracyM: $checkedConvert('accuracyM', (v) => v as num?),
        locationSource: $checkedConvert(
          'locationSource',
          (v) => $enumDecode(_$LocationSourceEnumMap, v),
        ),
        capturedAt: $checkedConvert(
          'capturedAt',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
        capturedAtSource: $checkedConvert(
          'capturedAtSource',
          (v) => $enumDecodeNullable(_$TimeSourceEnumMap, v),
        ),
        receivedAt: $checkedConvert(
          'receivedAt',
          (v) => DateTime.parse(v as String),
        ),
        collector: $checkedConvert(
          'collector',
          (v) =>
              v == null ? null : PersonRef.fromJson(v as Map<String, dynamic>),
        ),
        deviceId: $checkedConvert('deviceId', (v) => v as String?),
        taskId: $checkedConvert('taskId', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$MapPointToJson(MapPoint instance) => <String, dynamic>{
  'evidenceId': instance.evidenceId,
  'code': instance.code,
  'title': instance.title,
  'mediaType': _$MediaTypeEnumMap[instance.mediaType]!,
  'integrity': _$IntegrityStateEnumMap[instance.integrity]!,
  'lat': instance.lat,
  'lon': instance.lon,
  'accuracyM': instance.accuracyM,
  'locationSource': _$LocationSourceEnumMap[instance.locationSource]!,
  'capturedAt': instance.capturedAt?.toIso8601String(),
  'capturedAtSource': _$TimeSourceEnumMap[instance.capturedAtSource],
  'receivedAt': instance.receivedAt.toIso8601String(),
  'collector': instance.collector?.toJson(),
  'deviceId': instance.deviceId,
  'taskId': instance.taskId,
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

const _$IntegrityStateEnumMap = {
  IntegrityState.VERIFIED: 'VERIFIED',
  IntegrityState.UNVERIFIED: 'UNVERIFIED',
  IntegrityState.MISMATCH: 'MISMATCH',
  IntegrityState.UNAVAILABLE: 'UNAVAILABLE',
};

const _$LocationSourceEnumMap = {
  LocationSource.GPS: 'GPS',
  LocationSource.NETWORK: 'NETWORK',
  LocationSource.MANUAL: 'MANUAL',
  LocationSource.EXIF: 'EXIF',
  LocationSource.NONE: 'NONE',
};

const _$TimeSourceEnumMap = {
  TimeSource.DEVICE: 'DEVICE',
  TimeSource.SERVER: 'SERVER',
  TimeSource.TSA: 'TSA',
  TimeSource.LEDGER: 'LEDGER',
  TimeSource.EXIF: 'EXIF',
  TimeSource.MANUAL: 'MANUAL',
  TimeSource.EXTERNAL: 'EXTERNAL',
};
