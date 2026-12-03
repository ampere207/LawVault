// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'capture_manifest_captured_at.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CaptureManifestCapturedAtCWProxy {
  CaptureManifestCapturedAt value(DateTime value);

  CaptureManifestCapturedAt source_(
    CaptureManifestCapturedAtSource_Enum source_,
  );

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CaptureManifestCapturedAt(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CaptureManifestCapturedAt(...).copyWith(id: 12, name: "My name")
  /// ````
  CaptureManifestCapturedAt call({
    DateTime value,
    CaptureManifestCapturedAtSource_Enum source_,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCaptureManifestCapturedAt.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCaptureManifestCapturedAt.copyWith.fieldName(...)`
class _$CaptureManifestCapturedAtCWProxyImpl
    implements _$CaptureManifestCapturedAtCWProxy {
  const _$CaptureManifestCapturedAtCWProxyImpl(this._value);

  final CaptureManifestCapturedAt _value;

  @override
  CaptureManifestCapturedAt value(DateTime value) => this(value: value);

  @override
  CaptureManifestCapturedAt source_(
    CaptureManifestCapturedAtSource_Enum source_,
  ) => this(source_: source_);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CaptureManifestCapturedAt(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CaptureManifestCapturedAt(...).copyWith(id: 12, name: "My name")
  /// ````
  CaptureManifestCapturedAt call({
    Object? value = const $CopyWithPlaceholder(),
    Object? source_ = const $CopyWithPlaceholder(),
  }) {
    return CaptureManifestCapturedAt(
      value: value == const $CopyWithPlaceholder()
          ? _value.value
          // ignore: cast_nullable_to_non_nullable
          : value as DateTime,
      source_: source_ == const $CopyWithPlaceholder()
          ? _value.source_
          // ignore: cast_nullable_to_non_nullable
          : source_ as CaptureManifestCapturedAtSource_Enum,
    );
  }
}

extension $CaptureManifestCapturedAtCopyWith on CaptureManifestCapturedAt {
  /// Returns a callable class that can be used as follows: `instanceOfCaptureManifestCapturedAt.copyWith(...)` or like so:`instanceOfCaptureManifestCapturedAt.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CaptureManifestCapturedAtCWProxy get copyWith =>
      _$CaptureManifestCapturedAtCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CaptureManifestCapturedAt _$CaptureManifestCapturedAtFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CaptureManifestCapturedAt', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['value', 'source']);
  final val = CaptureManifestCapturedAt(
    value: $checkedConvert('value', (v) => DateTime.parse(v as String)),
    source_: $checkedConvert(
      'source',
      (v) => $enumDecode(_$CaptureManifestCapturedAtSource_EnumEnumMap, v),
    ),
  );
  return val;
}, fieldKeyMap: const {'source_': 'source'});

Map<String, dynamic> _$CaptureManifestCapturedAtToJson(
  CaptureManifestCapturedAt instance,
) => <String, dynamic>{
  'value': instance.value.toIso8601String(),
  'source': _$CaptureManifestCapturedAtSource_EnumEnumMap[instance.source_]!,
};

const _$CaptureManifestCapturedAtSource_EnumEnumMap = {
  CaptureManifestCapturedAtSource_Enum.DEVICE: 'DEVICE',
};
