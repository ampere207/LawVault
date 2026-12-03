// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'derivative.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$DerivativeCWProxy {
  Derivative id(String id);

  Derivative code(String code);

  Derivative pipeline(String pipeline);

  Derivative name(String name);

  Derivative label(String? label);

  Derivative mimeType(String mimeType);

  Derivative sha256(String sha256);

  Derivative sizeBytes(int sizeBytes);

  Derivative onLedger(bool onLedger);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Derivative(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Derivative(...).copyWith(id: 12, name: "My name")
  /// ````
  Derivative call({
    String id,
    String code,
    String pipeline,
    String name,
    String? label,
    String mimeType,
    String sha256,
    int sizeBytes,
    bool onLedger,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfDerivative.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfDerivative.copyWith.fieldName(...)`
class _$DerivativeCWProxyImpl implements _$DerivativeCWProxy {
  const _$DerivativeCWProxyImpl(this._value);

  final Derivative _value;

  @override
  Derivative id(String id) => this(id: id);

  @override
  Derivative code(String code) => this(code: code);

  @override
  Derivative pipeline(String pipeline) => this(pipeline: pipeline);

  @override
  Derivative name(String name) => this(name: name);

  @override
  Derivative label(String? label) => this(label: label);

  @override
  Derivative mimeType(String mimeType) => this(mimeType: mimeType);

  @override
  Derivative sha256(String sha256) => this(sha256: sha256);

  @override
  Derivative sizeBytes(int sizeBytes) => this(sizeBytes: sizeBytes);

  @override
  Derivative onLedger(bool onLedger) => this(onLedger: onLedger);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Derivative(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Derivative(...).copyWith(id: 12, name: "My name")
  /// ````
  Derivative call({
    Object? id = const $CopyWithPlaceholder(),
    Object? code = const $CopyWithPlaceholder(),
    Object? pipeline = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? label = const $CopyWithPlaceholder(),
    Object? mimeType = const $CopyWithPlaceholder(),
    Object? sha256 = const $CopyWithPlaceholder(),
    Object? sizeBytes = const $CopyWithPlaceholder(),
    Object? onLedger = const $CopyWithPlaceholder(),
  }) {
    return Derivative(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      code: code == const $CopyWithPlaceholder()
          ? _value.code
          // ignore: cast_nullable_to_non_nullable
          : code as String,
      pipeline: pipeline == const $CopyWithPlaceholder()
          ? _value.pipeline
          // ignore: cast_nullable_to_non_nullable
          : pipeline as String,
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
      label: label == const $CopyWithPlaceholder()
          ? _value.label
          // ignore: cast_nullable_to_non_nullable
          : label as String?,
      mimeType: mimeType == const $CopyWithPlaceholder()
          ? _value.mimeType
          // ignore: cast_nullable_to_non_nullable
          : mimeType as String,
      sha256: sha256 == const $CopyWithPlaceholder()
          ? _value.sha256
          // ignore: cast_nullable_to_non_nullable
          : sha256 as String,
      sizeBytes: sizeBytes == const $CopyWithPlaceholder()
          ? _value.sizeBytes
          // ignore: cast_nullable_to_non_nullable
          : sizeBytes as int,
      onLedger: onLedger == const $CopyWithPlaceholder()
          ? _value.onLedger
          // ignore: cast_nullable_to_non_nullable
          : onLedger as bool,
    );
  }
}

extension $DerivativeCopyWith on Derivative {
  /// Returns a callable class that can be used as follows: `instanceOfDerivative.copyWith(...)` or like so:`instanceOfDerivative.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$DerivativeCWProxy get copyWith => _$DerivativeCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Derivative _$DerivativeFromJson(Map<String, dynamic> json) =>
    $checkedCreate('Derivative', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'code',
          'pipeline',
          'name',
          'label',
          'mimeType',
          'sha256',
          'sizeBytes',
          'onLedger',
        ],
      );
      final val = Derivative(
        id: $checkedConvert('id', (v) => v as String),
        code: $checkedConvert('code', (v) => v as String),
        pipeline: $checkedConvert('pipeline', (v) => v as String),
        name: $checkedConvert('name', (v) => v as String),
        label: $checkedConvert('label', (v) => v as String?),
        mimeType: $checkedConvert('mimeType', (v) => v as String),
        sha256: $checkedConvert('sha256', (v) => v as String),
        sizeBytes: $checkedConvert('sizeBytes', (v) => (v as num).toInt()),
        onLedger: $checkedConvert('onLedger', (v) => v as bool),
      );
      return val;
    });

Map<String, dynamic> _$DerivativeToJson(Derivative instance) =>
    <String, dynamic>{
      'id': instance.id,
      'code': instance.code,
      'pipeline': instance.pipeline,
      'name': instance.name,
      'label': instance.label,
      'mimeType': instance.mimeType,
      'sha256': instance.sha256,
      'sizeBytes': instance.sizeBytes,
      'onLedger': instance.onLedger,
    };
