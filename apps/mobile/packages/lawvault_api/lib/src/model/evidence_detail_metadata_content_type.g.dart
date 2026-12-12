// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'evidence_detail_metadata_content_type.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$EvidenceDetailMetadataContentTypeCWProxy {
  EvidenceDetailMetadataContentType detected(String? detected);

  EvidenceDetailMetadataContentType agrees(bool? agrees);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `EvidenceDetailMetadataContentType(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// EvidenceDetailMetadataContentType(...).copyWith(id: 12, name: "My name")
  /// ````
  EvidenceDetailMetadataContentType call({String? detected, bool? agrees});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfEvidenceDetailMetadataContentType.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfEvidenceDetailMetadataContentType.copyWith.fieldName(...)`
class _$EvidenceDetailMetadataContentTypeCWProxyImpl
    implements _$EvidenceDetailMetadataContentTypeCWProxy {
  const _$EvidenceDetailMetadataContentTypeCWProxyImpl(this._value);

  final EvidenceDetailMetadataContentType _value;

  @override
  EvidenceDetailMetadataContentType detected(String? detected) =>
      this(detected: detected);

  @override
  EvidenceDetailMetadataContentType agrees(bool? agrees) =>
      this(agrees: agrees);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `EvidenceDetailMetadataContentType(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// EvidenceDetailMetadataContentType(...).copyWith(id: 12, name: "My name")
  /// ````
  EvidenceDetailMetadataContentType call({
    Object? detected = const $CopyWithPlaceholder(),
    Object? agrees = const $CopyWithPlaceholder(),
  }) {
    return EvidenceDetailMetadataContentType(
      detected: detected == const $CopyWithPlaceholder()
          ? _value.detected
          // ignore: cast_nullable_to_non_nullable
          : detected as String?,
      agrees: agrees == const $CopyWithPlaceholder()
          ? _value.agrees
          // ignore: cast_nullable_to_non_nullable
          : agrees as bool?,
    );
  }
}

extension $EvidenceDetailMetadataContentTypeCopyWith
    on EvidenceDetailMetadataContentType {
  /// Returns a callable class that can be used as follows: `instanceOfEvidenceDetailMetadataContentType.copyWith(...)` or like so:`instanceOfEvidenceDetailMetadataContentType.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$EvidenceDetailMetadataContentTypeCWProxy get copyWith =>
      _$EvidenceDetailMetadataContentTypeCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EvidenceDetailMetadataContentType _$EvidenceDetailMetadataContentTypeFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('EvidenceDetailMetadataContentType', json, (
  $checkedConvert,
) {
  $checkKeys(json, requiredKeys: const ['detected', 'agrees']);
  final val = EvidenceDetailMetadataContentType(
    detected: $checkedConvert('detected', (v) => v as String?),
    agrees: $checkedConvert('agrees', (v) => v as bool?),
  );
  return val;
});

Map<String, dynamic> _$EvidenceDetailMetadataContentTypeToJson(
  EvidenceDetailMetadataContentType instance,
) => <String, dynamic>{
  'detected': instance.detected,
  'agrees': instance.agrees,
};
