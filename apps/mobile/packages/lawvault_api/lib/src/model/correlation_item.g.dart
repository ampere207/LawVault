// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'correlation_item.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CorrelationItemCWProxy {
  CorrelationItem id(String id);

  CorrelationItem code(String code);

  CorrelationItem title(String title);

  CorrelationItem mediaType(String mediaType);

  CorrelationItem capturedAt(DateTime? capturedAt);

  CorrelationItem lat(num? lat);

  CorrelationItem lon(num? lon);

  CorrelationItem deviceId(String? deviceId);

  CorrelationItem collector(String? collector);

  CorrelationItem sha256(String sha256);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CorrelationItem(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CorrelationItem(...).copyWith(id: 12, name: "My name")
  /// ````
  CorrelationItem call({
    String id,
    String code,
    String title,
    String mediaType,
    DateTime? capturedAt,
    num? lat,
    num? lon,
    String? deviceId,
    String? collector,
    String sha256,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCorrelationItem.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCorrelationItem.copyWith.fieldName(...)`
class _$CorrelationItemCWProxyImpl implements _$CorrelationItemCWProxy {
  const _$CorrelationItemCWProxyImpl(this._value);

  final CorrelationItem _value;

  @override
  CorrelationItem id(String id) => this(id: id);

  @override
  CorrelationItem code(String code) => this(code: code);

  @override
  CorrelationItem title(String title) => this(title: title);

  @override
  CorrelationItem mediaType(String mediaType) => this(mediaType: mediaType);

  @override
  CorrelationItem capturedAt(DateTime? capturedAt) =>
      this(capturedAt: capturedAt);

  @override
  CorrelationItem lat(num? lat) => this(lat: lat);

  @override
  CorrelationItem lon(num? lon) => this(lon: lon);

  @override
  CorrelationItem deviceId(String? deviceId) => this(deviceId: deviceId);

  @override
  CorrelationItem collector(String? collector) => this(collector: collector);

  @override
  CorrelationItem sha256(String sha256) => this(sha256: sha256);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CorrelationItem(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CorrelationItem(...).copyWith(id: 12, name: "My name")
  /// ````
  CorrelationItem call({
    Object? id = const $CopyWithPlaceholder(),
    Object? code = const $CopyWithPlaceholder(),
    Object? title = const $CopyWithPlaceholder(),
    Object? mediaType = const $CopyWithPlaceholder(),
    Object? capturedAt = const $CopyWithPlaceholder(),
    Object? lat = const $CopyWithPlaceholder(),
    Object? lon = const $CopyWithPlaceholder(),
    Object? deviceId = const $CopyWithPlaceholder(),
    Object? collector = const $CopyWithPlaceholder(),
    Object? sha256 = const $CopyWithPlaceholder(),
  }) {
    return CorrelationItem(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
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
          : mediaType as String,
      capturedAt: capturedAt == const $CopyWithPlaceholder()
          ? _value.capturedAt
          // ignore: cast_nullable_to_non_nullable
          : capturedAt as DateTime?,
      lat: lat == const $CopyWithPlaceholder()
          ? _value.lat
          // ignore: cast_nullable_to_non_nullable
          : lat as num?,
      lon: lon == const $CopyWithPlaceholder()
          ? _value.lon
          // ignore: cast_nullable_to_non_nullable
          : lon as num?,
      deviceId: deviceId == const $CopyWithPlaceholder()
          ? _value.deviceId
          // ignore: cast_nullable_to_non_nullable
          : deviceId as String?,
      collector: collector == const $CopyWithPlaceholder()
          ? _value.collector
          // ignore: cast_nullable_to_non_nullable
          : collector as String?,
      sha256: sha256 == const $CopyWithPlaceholder()
          ? _value.sha256
          // ignore: cast_nullable_to_non_nullable
          : sha256 as String,
    );
  }
}

extension $CorrelationItemCopyWith on CorrelationItem {
  /// Returns a callable class that can be used as follows: `instanceOfCorrelationItem.copyWith(...)` or like so:`instanceOfCorrelationItem.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CorrelationItemCWProxy get copyWith => _$CorrelationItemCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CorrelationItem _$CorrelationItemFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CorrelationItem', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'code',
          'title',
          'mediaType',
          'capturedAt',
          'lat',
          'lon',
          'deviceId',
          'collector',
          'sha256',
        ],
      );
      final val = CorrelationItem(
        id: $checkedConvert('id', (v) => v as String),
        code: $checkedConvert('code', (v) => v as String),
        title: $checkedConvert('title', (v) => v as String),
        mediaType: $checkedConvert('mediaType', (v) => v as String),
        capturedAt: $checkedConvert(
          'capturedAt',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
        lat: $checkedConvert('lat', (v) => v as num?),
        lon: $checkedConvert('lon', (v) => v as num?),
        deviceId: $checkedConvert('deviceId', (v) => v as String?),
        collector: $checkedConvert('collector', (v) => v as String?),
        sha256: $checkedConvert('sha256', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$CorrelationItemToJson(CorrelationItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'code': instance.code,
      'title': instance.title,
      'mediaType': instance.mediaType,
      'capturedAt': instance.capturedAt?.toIso8601String(),
      'lat': instance.lat,
      'lon': instance.lon,
      'deviceId': instance.deviceId,
      'collector': instance.collector,
      'sha256': instance.sha256,
    };
