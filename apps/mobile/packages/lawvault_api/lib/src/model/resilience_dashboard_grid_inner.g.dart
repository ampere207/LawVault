// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'resilience_dashboard_grid_inner.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ResilienceDashboardGridInnerCWProxy {
  ResilienceDashboardGridInner backend(
    ResilienceDashboardGridInnerBackendEnum backend,
  );

  ResilienceDashboardGridInner healthy(int healthy);

  ResilienceDashboardGridInner unavailable(int unavailable);

  ResilienceDashboardGridInner missing(int missing);

  ResilienceDashboardGridInner corrupt(int corrupt);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ResilienceDashboardGridInner(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ResilienceDashboardGridInner(...).copyWith(id: 12, name: "My name")
  /// ````
  ResilienceDashboardGridInner call({
    ResilienceDashboardGridInnerBackendEnum backend,
    int healthy,
    int unavailable,
    int missing,
    int corrupt,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfResilienceDashboardGridInner.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfResilienceDashboardGridInner.copyWith.fieldName(...)`
class _$ResilienceDashboardGridInnerCWProxyImpl
    implements _$ResilienceDashboardGridInnerCWProxy {
  const _$ResilienceDashboardGridInnerCWProxyImpl(this._value);

  final ResilienceDashboardGridInner _value;

  @override
  ResilienceDashboardGridInner backend(
    ResilienceDashboardGridInnerBackendEnum backend,
  ) => this(backend: backend);

  @override
  ResilienceDashboardGridInner healthy(int healthy) => this(healthy: healthy);

  @override
  ResilienceDashboardGridInner unavailable(int unavailable) =>
      this(unavailable: unavailable);

  @override
  ResilienceDashboardGridInner missing(int missing) => this(missing: missing);

  @override
  ResilienceDashboardGridInner corrupt(int corrupt) => this(corrupt: corrupt);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ResilienceDashboardGridInner(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ResilienceDashboardGridInner(...).copyWith(id: 12, name: "My name")
  /// ````
  ResilienceDashboardGridInner call({
    Object? backend = const $CopyWithPlaceholder(),
    Object? healthy = const $CopyWithPlaceholder(),
    Object? unavailable = const $CopyWithPlaceholder(),
    Object? missing = const $CopyWithPlaceholder(),
    Object? corrupt = const $CopyWithPlaceholder(),
  }) {
    return ResilienceDashboardGridInner(
      backend: backend == const $CopyWithPlaceholder()
          ? _value.backend
          // ignore: cast_nullable_to_non_nullable
          : backend as ResilienceDashboardGridInnerBackendEnum,
      healthy: healthy == const $CopyWithPlaceholder()
          ? _value.healthy
          // ignore: cast_nullable_to_non_nullable
          : healthy as int,
      unavailable: unavailable == const $CopyWithPlaceholder()
          ? _value.unavailable
          // ignore: cast_nullable_to_non_nullable
          : unavailable as int,
      missing: missing == const $CopyWithPlaceholder()
          ? _value.missing
          // ignore: cast_nullable_to_non_nullable
          : missing as int,
      corrupt: corrupt == const $CopyWithPlaceholder()
          ? _value.corrupt
          // ignore: cast_nullable_to_non_nullable
          : corrupt as int,
    );
  }
}

extension $ResilienceDashboardGridInnerCopyWith
    on ResilienceDashboardGridInner {
  /// Returns a callable class that can be used as follows: `instanceOfResilienceDashboardGridInner.copyWith(...)` or like so:`instanceOfResilienceDashboardGridInner.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ResilienceDashboardGridInnerCWProxy get copyWith =>
      _$ResilienceDashboardGridInnerCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ResilienceDashboardGridInner _$ResilienceDashboardGridInnerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ResilienceDashboardGridInner', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'backend',
      'healthy',
      'unavailable',
      'missing',
      'corrupt',
    ],
  );
  final val = ResilienceDashboardGridInner(
    backend: $checkedConvert(
      'backend',
      (v) => $enumDecode(_$ResilienceDashboardGridInnerBackendEnumEnumMap, v),
    ),
    healthy: $checkedConvert('healthy', (v) => (v as num).toInt()),
    unavailable: $checkedConvert('unavailable', (v) => (v as num).toInt()),
    missing: $checkedConvert('missing', (v) => (v as num).toInt()),
    corrupt: $checkedConvert('corrupt', (v) => (v as num).toInt()),
  );
  return val;
});

Map<String, dynamic> _$ResilienceDashboardGridInnerToJson(
  ResilienceDashboardGridInner instance,
) => <String, dynamic>{
  'backend':
      _$ResilienceDashboardGridInnerBackendEnumEnumMap[instance.backend]!,
  'healthy': instance.healthy,
  'unavailable': instance.unavailable,
  'missing': instance.missing,
  'corrupt': instance.corrupt,
};

const _$ResilienceDashboardGridInnerBackendEnumEnumMap = {
  ResilienceDashboardGridInnerBackendEnum.IPFS: 'IPFS',
  ResilienceDashboardGridInnerBackendEnum.S3: 'S3',
  ResilienceDashboardGridInnerBackendEnum.LOCAL: 'LOCAL',
};
