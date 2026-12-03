// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'anomaly_evidence.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AnomalyEvidenceCWProxy {
  AnomalyEvidence id(String id);

  AnomalyEvidence code(String code);

  AnomalyEvidence title(String title);

  AnomalyEvidence mediaType(String mediaType);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AnomalyEvidence(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AnomalyEvidence(...).copyWith(id: 12, name: "My name")
  /// ````
  AnomalyEvidence call({
    String id,
    String code,
    String title,
    String mediaType,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfAnomalyEvidence.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfAnomalyEvidence.copyWith.fieldName(...)`
class _$AnomalyEvidenceCWProxyImpl implements _$AnomalyEvidenceCWProxy {
  const _$AnomalyEvidenceCWProxyImpl(this._value);

  final AnomalyEvidence _value;

  @override
  AnomalyEvidence id(String id) => this(id: id);

  @override
  AnomalyEvidence code(String code) => this(code: code);

  @override
  AnomalyEvidence title(String title) => this(title: title);

  @override
  AnomalyEvidence mediaType(String mediaType) => this(mediaType: mediaType);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AnomalyEvidence(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AnomalyEvidence(...).copyWith(id: 12, name: "My name")
  /// ````
  AnomalyEvidence call({
    Object? id = const $CopyWithPlaceholder(),
    Object? code = const $CopyWithPlaceholder(),
    Object? title = const $CopyWithPlaceholder(),
    Object? mediaType = const $CopyWithPlaceholder(),
  }) {
    return AnomalyEvidence(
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
    );
  }
}

extension $AnomalyEvidenceCopyWith on AnomalyEvidence {
  /// Returns a callable class that can be used as follows: `instanceOfAnomalyEvidence.copyWith(...)` or like so:`instanceOfAnomalyEvidence.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AnomalyEvidenceCWProxy get copyWith => _$AnomalyEvidenceCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AnomalyEvidence _$AnomalyEvidenceFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AnomalyEvidence', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['id', 'code', 'title', 'mediaType'],
      );
      final val = AnomalyEvidence(
        id: $checkedConvert('id', (v) => v as String),
        code: $checkedConvert('code', (v) => v as String),
        title: $checkedConvert('title', (v) => v as String),
        mediaType: $checkedConvert('mediaType', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$AnomalyEvidenceToJson(AnomalyEvidence instance) =>
    <String, dynamic>{
      'id': instance.id,
      'code': instance.code,
      'title': instance.title,
      'mediaType': instance.mediaType,
    };
