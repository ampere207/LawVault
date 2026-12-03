// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'correlation_reason.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CorrelationReasonCWProxy {
  CorrelationReason feature(String feature);

  CorrelationReason text(String text);

  CorrelationReason weight(num weight);

  CorrelationReason label(String label);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CorrelationReason(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CorrelationReason(...).copyWith(id: 12, name: "My name")
  /// ````
  CorrelationReason call({
    String feature,
    String text,
    num weight,
    String label,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCorrelationReason.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCorrelationReason.copyWith.fieldName(...)`
class _$CorrelationReasonCWProxyImpl implements _$CorrelationReasonCWProxy {
  const _$CorrelationReasonCWProxyImpl(this._value);

  final CorrelationReason _value;

  @override
  CorrelationReason feature(String feature) => this(feature: feature);

  @override
  CorrelationReason text(String text) => this(text: text);

  @override
  CorrelationReason weight(num weight) => this(weight: weight);

  @override
  CorrelationReason label(String label) => this(label: label);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CorrelationReason(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CorrelationReason(...).copyWith(id: 12, name: "My name")
  /// ````
  CorrelationReason call({
    Object? feature = const $CopyWithPlaceholder(),
    Object? text = const $CopyWithPlaceholder(),
    Object? weight = const $CopyWithPlaceholder(),
    Object? label = const $CopyWithPlaceholder(),
  }) {
    return CorrelationReason(
      feature: feature == const $CopyWithPlaceholder()
          ? _value.feature
          // ignore: cast_nullable_to_non_nullable
          : feature as String,
      text: text == const $CopyWithPlaceholder()
          ? _value.text
          // ignore: cast_nullable_to_non_nullable
          : text as String,
      weight: weight == const $CopyWithPlaceholder()
          ? _value.weight
          // ignore: cast_nullable_to_non_nullable
          : weight as num,
      label: label == const $CopyWithPlaceholder()
          ? _value.label
          // ignore: cast_nullable_to_non_nullable
          : label as String,
    );
  }
}

extension $CorrelationReasonCopyWith on CorrelationReason {
  /// Returns a callable class that can be used as follows: `instanceOfCorrelationReason.copyWith(...)` or like so:`instanceOfCorrelationReason.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CorrelationReasonCWProxy get copyWith =>
      _$CorrelationReasonCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CorrelationReason _$CorrelationReasonFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CorrelationReason', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['feature', 'text', 'weight', 'label'],
      );
      final val = CorrelationReason(
        feature: $checkedConvert('feature', (v) => v as String),
        text: $checkedConvert('text', (v) => v as String),
        weight: $checkedConvert('weight', (v) => v as num),
        label: $checkedConvert('label', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$CorrelationReasonToJson(CorrelationReason instance) =>
    <String, dynamic>{
      'feature': instance.feature,
      'text': instance.text,
      'weight': instance.weight,
      'label': instance.label,
    };
