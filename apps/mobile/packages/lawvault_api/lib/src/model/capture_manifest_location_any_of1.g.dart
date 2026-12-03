// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'capture_manifest_location_any_of1.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CaptureManifestLocationAnyOf1CWProxy {
  CaptureManifestLocationAnyOf1 source_(
    CaptureManifestLocationAnyOf1Source_Enum source_,
  );

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CaptureManifestLocationAnyOf1(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CaptureManifestLocationAnyOf1(...).copyWith(id: 12, name: "My name")
  /// ````
  CaptureManifestLocationAnyOf1 call({
    CaptureManifestLocationAnyOf1Source_Enum source_,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCaptureManifestLocationAnyOf1.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCaptureManifestLocationAnyOf1.copyWith.fieldName(...)`
class _$CaptureManifestLocationAnyOf1CWProxyImpl
    implements _$CaptureManifestLocationAnyOf1CWProxy {
  const _$CaptureManifestLocationAnyOf1CWProxyImpl(this._value);

  final CaptureManifestLocationAnyOf1 _value;

  @override
  CaptureManifestLocationAnyOf1 source_(
    CaptureManifestLocationAnyOf1Source_Enum source_,
  ) => this(source_: source_);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CaptureManifestLocationAnyOf1(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CaptureManifestLocationAnyOf1(...).copyWith(id: 12, name: "My name")
  /// ````
  CaptureManifestLocationAnyOf1 call({
    Object? source_ = const $CopyWithPlaceholder(),
  }) {
    return CaptureManifestLocationAnyOf1(
      source_: source_ == const $CopyWithPlaceholder()
          ? _value.source_
          // ignore: cast_nullable_to_non_nullable
          : source_ as CaptureManifestLocationAnyOf1Source_Enum,
    );
  }
}

extension $CaptureManifestLocationAnyOf1CopyWith
    on CaptureManifestLocationAnyOf1 {
  /// Returns a callable class that can be used as follows: `instanceOfCaptureManifestLocationAnyOf1.copyWith(...)` or like so:`instanceOfCaptureManifestLocationAnyOf1.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CaptureManifestLocationAnyOf1CWProxy get copyWith =>
      _$CaptureManifestLocationAnyOf1CWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CaptureManifestLocationAnyOf1 _$CaptureManifestLocationAnyOf1FromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CaptureManifestLocationAnyOf1', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['source']);
  final val = CaptureManifestLocationAnyOf1(
    source_: $checkedConvert(
      'source',
      (v) => $enumDecode(_$CaptureManifestLocationAnyOf1Source_EnumEnumMap, v),
    ),
  );
  return val;
}, fieldKeyMap: const {'source_': 'source'});

Map<String, dynamic> _$CaptureManifestLocationAnyOf1ToJson(
  CaptureManifestLocationAnyOf1 instance,
) => <String, dynamic>{
  'source':
      _$CaptureManifestLocationAnyOf1Source_EnumEnumMap[instance.source_]!,
};

const _$CaptureManifestLocationAnyOf1Source_EnumEnumMap = {
  CaptureManifestLocationAnyOf1Source_Enum.NONE: 'NONE',
};
