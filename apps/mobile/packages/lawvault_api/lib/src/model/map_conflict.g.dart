// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'map_conflict.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MapConflictCWProxy {
  MapConflict kind(MapConflictKindEnum kind);

  MapConflict evidenceIds(List<String> evidenceIds);

  MapConflict summary(String summary);

  MapConflict distanceM(num? distanceM);

  MapConflict seconds(num? seconds);

  MapConflict anomalyId(String? anomalyId);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MapConflict(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MapConflict(...).copyWith(id: 12, name: "My name")
  /// ````
  MapConflict call({
    MapConflictKindEnum kind,
    List<String> evidenceIds,
    String summary,
    num? distanceM,
    num? seconds,
    String? anomalyId,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfMapConflict.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfMapConflict.copyWith.fieldName(...)`
class _$MapConflictCWProxyImpl implements _$MapConflictCWProxy {
  const _$MapConflictCWProxyImpl(this._value);

  final MapConflict _value;

  @override
  MapConflict kind(MapConflictKindEnum kind) => this(kind: kind);

  @override
  MapConflict evidenceIds(List<String> evidenceIds) =>
      this(evidenceIds: evidenceIds);

  @override
  MapConflict summary(String summary) => this(summary: summary);

  @override
  MapConflict distanceM(num? distanceM) => this(distanceM: distanceM);

  @override
  MapConflict seconds(num? seconds) => this(seconds: seconds);

  @override
  MapConflict anomalyId(String? anomalyId) => this(anomalyId: anomalyId);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MapConflict(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MapConflict(...).copyWith(id: 12, name: "My name")
  /// ````
  MapConflict call({
    Object? kind = const $CopyWithPlaceholder(),
    Object? evidenceIds = const $CopyWithPlaceholder(),
    Object? summary = const $CopyWithPlaceholder(),
    Object? distanceM = const $CopyWithPlaceholder(),
    Object? seconds = const $CopyWithPlaceholder(),
    Object? anomalyId = const $CopyWithPlaceholder(),
  }) {
    return MapConflict(
      kind: kind == const $CopyWithPlaceholder()
          ? _value.kind
          // ignore: cast_nullable_to_non_nullable
          : kind as MapConflictKindEnum,
      evidenceIds: evidenceIds == const $CopyWithPlaceholder()
          ? _value.evidenceIds
          // ignore: cast_nullable_to_non_nullable
          : evidenceIds as List<String>,
      summary: summary == const $CopyWithPlaceholder()
          ? _value.summary
          // ignore: cast_nullable_to_non_nullable
          : summary as String,
      distanceM: distanceM == const $CopyWithPlaceholder()
          ? _value.distanceM
          // ignore: cast_nullable_to_non_nullable
          : distanceM as num?,
      seconds: seconds == const $CopyWithPlaceholder()
          ? _value.seconds
          // ignore: cast_nullable_to_non_nullable
          : seconds as num?,
      anomalyId: anomalyId == const $CopyWithPlaceholder()
          ? _value.anomalyId
          // ignore: cast_nullable_to_non_nullable
          : anomalyId as String?,
    );
  }
}

extension $MapConflictCopyWith on MapConflict {
  /// Returns a callable class that can be used as follows: `instanceOfMapConflict.copyWith(...)` or like so:`instanceOfMapConflict.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MapConflictCWProxy get copyWith => _$MapConflictCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MapConflict _$MapConflictFromJson(Map<String, dynamic> json) =>
    $checkedCreate('MapConflict', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'kind',
          'evidenceIds',
          'summary',
          'distanceM',
          'seconds',
          'anomalyId',
        ],
      );
      final val = MapConflict(
        kind: $checkedConvert(
          'kind',
          (v) => $enumDecode(_$MapConflictKindEnumEnumMap, v),
        ),
        evidenceIds: $checkedConvert(
          'evidenceIds',
          (v) => (v as List<dynamic>).map((e) => e as String).toList(),
        ),
        summary: $checkedConvert('summary', (v) => v as String),
        distanceM: $checkedConvert('distanceM', (v) => v as num?),
        seconds: $checkedConvert('seconds', (v) => v as num?),
        anomalyId: $checkedConvert('anomalyId', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$MapConflictToJson(MapConflict instance) =>
    <String, dynamic>{
      'kind': _$MapConflictKindEnumEnumMap[instance.kind]!,
      'evidenceIds': instance.evidenceIds,
      'summary': instance.summary,
      'distanceM': instance.distanceM,
      'seconds': instance.seconds,
      'anomalyId': instance.anomalyId,
    };

const _$MapConflictKindEnumEnumMap = {
  MapConflictKindEnum.TRAVEL_SPEED: 'TRAVEL_SPEED',
  MapConflictKindEnum.SCREENING_FLAG: 'SCREENING_FLAG',
};
